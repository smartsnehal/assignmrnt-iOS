//
//  SearchViewModel.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation
import Combine

final class SearchViewModel: ObservableObject {

    @Published var query = ""
    @Published var results: [Article] = []
    @Published var isLoading = false

    private let repository: NewsRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()

    init(repository: NewsRepositoryProtocol = DefaultNewsRepository()) {
        self.repository = repository

        $query
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .handleEvents(receiveOutput: { [weak self] query in
                guard let self else { return }
                if query.trimmingCharacters(in: .whitespaces).isEmpty {
                    results = []
                    isLoading = false
                } else {
                    isLoading = true
                }
            })
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .flatMap { [repository] query in
                repository.search(query: query)
                    .replaceError(with: [])
            }
            .sink { [weak self] articles in
                self?.isLoading = false
                self?.results = articles
            }
            .store(in: &cancellables)
    }
}
