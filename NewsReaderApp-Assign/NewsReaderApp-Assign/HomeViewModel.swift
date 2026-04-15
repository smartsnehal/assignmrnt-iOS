//
//  HomeViewModel.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation
import SwiftData
import Combine

final class HomeViewModel: ObservableObject {

    @Published var articles: [Article] = []

    private let service: NewsServiceProtocol
    private var cancellables = Set<AnyCancellable>()

    init(service: NewsServiceProtocol = NewsService()) {
        self.service = service
    }

    func load() {
        service.fetchNews(category: "general")
            .replaceError(with: [])
            .sink { [weak self] articles in
                self?.articles = articles
            }
            .store(in: &cancellables)
    }
}
