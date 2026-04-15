//
//  BookmarkStore.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation
import Combine
import UIKit

// Presentation layer — owns reactive state, delegates persistence to the repository
final class BookmarkStore: ObservableObject {

    @Published private(set) var items: [Article] = []

    private let repository: BookmarkRepositoryProtocol

    init(repository: BookmarkRepositoryProtocol = UserDefaultsBookmarkRepository()) {
        self.repository = repository
        items = repository.load()
    }

    func toggle(_ article: Article) {
        if isBookmarked(article) {
            items.removeAll { $0.id == article.id }
        } else {
            items.append(article)
        }
        repository.save(items)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func isBookmarked(_ article: Article) -> Bool {
        items.contains { $0.id == article.id }
    }
}
