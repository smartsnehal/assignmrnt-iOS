//
//  NewsService.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Combine
import SwiftUI
import Foundation

protocol NewsServiceProtocol {
    func fetchNews(category: String) -> AnyPublisher<[Article], Error>
    func searchNews(query: String) -> AnyPublisher<[Article], Error>
}

final class NewsService: NewsServiceProtocol {

    func fetchNews(category: String) -> AnyPublisher<[Article], Error> {

        let url = URL(string:
            "https://newsapi.org/v2/top-headlines?country=us&category=\(category)&apiKey=\(APIConfig.apiKey)"
        )!

        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: NewsResponse.self, decoder: JSONDecoder())
            .map { $0.articles.map { $0.toDomain(category: category) } }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }

    func searchNews(query: String) -> AnyPublisher<[Article], Error> {

        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        let url = URL(string:
            "https://newsapi.org/v2/everything?q=\(encoded)&apiKey=\(APIConfig.apiKey)"
        )!

        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: NewsResponse.self, decoder: JSONDecoder())
            .map { $0.articles.map { $0.toDomain(category: "search") } }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
