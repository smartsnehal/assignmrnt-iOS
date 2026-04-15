//
//  SearchViewModel.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation
import Combine
import SwiftUI

final class SearchViewModel: ObservableObject {

    @Published var query = ""
    @Published var results: [Article] = []
    @Published var isLoading = false

    @AppStorage("selectedLanguage") private var selectedLanguage = AppLanguage.english.rawValue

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
            .flatMap { [weak self] query -> AnyPublisher<[Article], Never> in
                guard let self else { return Just([]).eraseToAnyPublisher() }
                return repository.search(query: query, language: selectedLanguage)
                    .replaceError(with: [])
                    .eraseToAnyPublisher()
            }
            .sink { [weak self] articles in
                self?.isLoading = false
                self?.results = articles
            }
            .store(in: &cancellables)
    }
}
