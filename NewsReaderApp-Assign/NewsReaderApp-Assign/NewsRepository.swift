//
//  NewsRepository.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Combine

// Domain boundary — ViewModels depend on this, not on the network layer
protocol NewsRepositoryProtocol {
    func fetchHeadlines(category: String, page: Int, language: String) -> AnyPublisher<(articles: [Article], total: Int), Error>
    func search(query: String, language: String) -> AnyPublisher<[Article], Error>
}

// Data layer — adapts NewsService to the domain protocol.
// Caching, retry logic, or offline support would live here,
// without ViewModels ever knowing about it.
final class DefaultNewsRepository: NewsRepositoryProtocol {

    private let service: NewsServiceProtocol

    init(service: NewsServiceProtocol = NewsService()) {
        self.service = service
    }

    func fetchHeadlines(category: String, page: Int, language: String) -> AnyPublisher<(articles: [Article], total: Int), Error> {
        service.fetchNews(category: category, page: page, language: language)
    }

    func search(query: String, language: String) -> AnyPublisher<[Article], Error> {
        service.searchNews(query: query, language: language)
    }
}
