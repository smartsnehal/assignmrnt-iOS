//
//  HomeViewModel.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation
import Combine

final class HomeViewModel: ObservableObject {

    @Published var articles: [Article] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let repository: NewsRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var currentPage = 1
    private var totalResults = 0
    private let pageSize = 20

    init(repository: NewsRepositoryProtocol = DefaultNewsRepository()) {
        self.repository = repository
    }

    func load() {
        guard !isLoading else { return }
        currentPage = 1
        totalResults = 0
        articles = []
        fetchPage()
    }

    func loadMoreIfNeeded(after article: Article) {
        guard !isLoading,
              articles.count < totalResults,
              article.id == articles.last?.id else { return }
        currentPage += 1
        fetchPage()
    }

    private func fetchPage() {
        isLoading = true
        errorMessage = nil

        repository.fetchHeadlines(category: "general", page: currentPage)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] result in
                    guard let self else { return }
                    totalResults = result.total
                    articles.append(contentsOf: result.articles)
                }
            )
            .store(in: &cancellables)
    }
}
