//
//  Untitled.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI
import Foundation
import Combine

final class SearchViewModel: ObservableObject {

    @Published var query = ""
    @Published var results: [Article] = []

    private let service: NewsServiceProtocol
    private var cancellables = Set<AnyCancellable>()

    init(service: NewsServiceProtocol = NewsService()) {
        self.service = service

        $query
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .flatMap { query in
                service.searchNews(query: query)
                    .replaceError(with: [])
            }
            .assign(to: &$results)
    }
}
