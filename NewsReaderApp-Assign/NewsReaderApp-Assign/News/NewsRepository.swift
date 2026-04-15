//
//  NewsRepository.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Combine
import Foundation

// Domain boundary — ViewModels depend on this, not on the network layer
protocol NewsRepositoryProtocol {
    func fetchHeadlines(category: String, page: Int, language: String) -> AnyPublisher<(articles: [Article], total: Int), Error>
    func search(query: String, language: String) -> AnyPublisher<[Article], Error>
}

// Data layer — adapts NewsService to the domain protocol.
// Offline caching lives here so ViewModels never know about it.
final class DefaultNewsRepository: NewsRepositoryProtocol {

    private let service: NewsServiceProtocol
    private let cache = ArticleCache()

    init(service: NewsServiceProtocol = NewsService()) {
        self.service = service
    }

    func fetchHeadlines(category: String, page: Int, language: String) -> AnyPublisher<(articles: [Article], total: Int), Error> {
        let key = cache.cacheKey(category: category, language: language)

        return service.fetchNews(category: category, page: page, language: language)
            .handleEvents(receiveOutput: { [weak self] result in
                // Only cache the first page — pagination data is too large and gets stale fast
                if page == 1 {
                    self?.cache.save(result.articles, for: key)
                }
            })
            .catch { [weak self] error -> AnyPublisher<(articles: [Article], total: Int), Error> in
                // Network failed — serve cached data for page 1 if we have it
                if page == 1, let cached = self?.cache.load(for: key) {
                    return Just((cached, cached.count))
                        .setFailureType(to: Error.self)
                        .eraseToAnyPublisher()
                }
                return Fail(error: error).eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }

    func search(query: String, language: String) -> AnyPublisher<[Article], Error> {
        // Search results are dynamic — no caching
        service.searchNews(query: query, language: language)
    }
}
