//
//  NewsService.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Combine
import Foundation

protocol NewsServiceProtocol {
    func fetchNews(category: String, page: Int, language: String) -> AnyPublisher<(articles: [Article], total: Int), Error>
    func searchNews(query: String, language: String) -> AnyPublisher<[Article], Error>
}

final class NewsService: NewsServiceProtocol {

    private let session: URLSession
    private let pageSize = 20

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchNews(category: String, page: Int, language: String) -> AnyPublisher<(articles: [Article], total: Int), Error> {
        // top-headlines supports country+category for English;
        // for other languages switch to /everything with a language filter.
        let urlString: String
        if language == "en" {
            urlString = "https://newsapi.org/v2/top-headlines?country=us&category=\(category)&page=\(page)&pageSize=\(pageSize)"
        } else {
            let encoded = category.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? category
            urlString = "https://newsapi.org/v2/everything?q=\(encoded)&language=\(language)&sortBy=publishedAt&page=\(page)&pageSize=\(pageSize)"
        }

        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }

        return session.dataTaskPublisher(for: makeRequest(url))
            .map(\.data)
            .decode(type: NewsResponse.self, decoder: JSONDecoder())
            .map { ($0.articles.map { $0.toDomain(category: category) }, $0.totalResults) }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func searchNews(query: String, language: String) -> AnyPublisher<[Article], Error> {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }

        let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmed
        guard let url = URL(string: "https://newsapi.org/v2/everything?q=\(encoded)&language=\(language)&sortBy=publishedAt") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }

        return session.dataTaskPublisher(for: makeRequest(url))
            .map(\.data)
            .decode(type: NewsResponse.self, decoder: JSONDecoder())
            .map { $0.articles.map { $0.toDomain(category: "search") } }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    // key in header so it doesn't show up in proxy logs
    private func makeRequest(_ url: URL) -> URLRequest {
        var request = URLRequest(url: url)
        request.setValue(APIConfig.apiKey, forHTTPHeaderField: "X-Api-Key")
        return request
    }
}
