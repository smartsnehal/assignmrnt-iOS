//
//  HomeViewModel.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation
import Combine
import SwiftUI

final class HomeViewModel: ObservableObject {

    @Published var articles: [Article] = []
    @Published var trendingArticles: [Article] = []
    @Published var selectedCategory: NewsCategory = .general
    @Published var isLoading = false
    @Published var errorMessage: String?

    @AppStorage("selectedLanguage") private var selectedLanguage = AppLanguage.english.rawValue

    private let repository: NewsRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var currentPage = 1
    private var totalResults = 0
    private let pageSize = 20

    init(repository: NewsRepositoryProtocol = DefaultNewsRepository()) {
        self.repository = repository

        // Reload whenever the user switches language from the picker
        UserDefaults.standard.publisher(for: \.selectedLanguage)
            .dropFirst()
            .sink { [weak self] _ in self?.load() }
            .store(in: &cancellables)
    }

    func load() {
        guard !isLoading else { return }
        currentPage = 1
        totalResults = 0
        articles = []
        trendingArticles = []
        fetchPage()
    }

    func selectCategory(_ category: NewsCategory) {
        guard category != selectedCategory else { return }
        selectedCategory = category
        load()
    }

    func loadMoreIfNeeded(after article: Article) {
        guard !isLoading,
              articles.count < totalResults,
              article.id == articles.last?.id else { return }
        currentPage += 1
        fetchPage()
    }

    @MainActor
    func refresh() async {
        await withCheckedContinuation { continuation in
            currentPage = 1
            totalResults = 0
            articles = []
            trendingArticles = []
            isLoading = true
            errorMessage = nil

            repository.fetchHeadlines(category: selectedCategory.rawValue, page: 1, language: selectedLanguage)
                .sink(
                    receiveCompletion: { [weak self] completion in
                        self?.isLoading = false
                        if case .failure(let error) = completion {
                            self?.errorMessage = error.localizedDescription
                        }
                        continuation.resume()
                    },
                    receiveValue: { [weak self] result in
                        guard let self else { return }
                        totalResults = result.total
                        trendingArticles = Array(result.articles.prefix(5))
                        articles = result.articles
                    }
                )
                .store(in: &cancellables)
        }
    }

    private func fetchPage() {
        isLoading = true
        errorMessage = nil

        repository.fetchHeadlines(category: selectedCategory.rawValue, page: currentPage, language: selectedLanguage)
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
                    if currentPage == 1 {
                        trendingArticles = Array(result.articles.prefix(5))
                    }
                    articles.append(contentsOf: result.articles)
                }
            )
            .store(in: &cancellables)
    }
}

// KVO key for UserDefaults publisher
extension UserDefaults {
    @objc dynamic var selectedLanguage: String {
        get { string(forKey: "selectedLanguage") ?? AppLanguage.english.rawValue }
        set { set(newValue, forKey: "selectedLanguage") }
    }
}
