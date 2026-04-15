//
//  HomeViewModel.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation
import Combine
import SwiftUI
import SystemConfiguration

final class HomeViewModel: ObservableObject {

    @Published var articles: [Article] = []
    @Published var trendingArticles: [Article] = []
    @Published var selectedCategory: NewsCategory = .general
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isOffline = false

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

            let networkAvailable = isNetworkAvailable()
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
                        isOffline = !networkAvailable
                    }
                )
                .store(in: &cancellables)
        }
    }

    private func fetchPage() {
        isLoading = true
        errorMessage = nil

        // Probe network availability before the fetch so we can flag cached results
        let networkAvailable = isNetworkAvailable()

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
                        isOffline = !networkAvailable
                    }
                    articles.append(contentsOf: result.articles)
                }
            )
            .store(in: &cancellables)
    }

    // Simple reachability check — tries to reach a known host synchronously.
    // Good enough for a flag; not a replacement for NWPathMonitor in a real app.
    private func isNetworkAvailable() -> Bool {
        var flags = SCNetworkReachabilityFlags()
        guard let reachability = SCNetworkReachabilityCreateWithName(nil, "newsapi.org") else {
            return false
        }
        SCNetworkReachabilityGetFlags(reachability, &flags)
        return flags.contains(.reachable) && !flags.contains(.connectionRequired)
    }
}

// KVO key for UserDefaults publisher
extension UserDefaults {
    @objc dynamic var selectedLanguage: String {
        get { string(forKey: "selectedLanguage") ?? AppLanguage.english.rawValue }
        set { set(newValue, forKey: "selectedLanguage") }
    }
}
