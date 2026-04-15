//
//  BookmarkRepository.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation

// Domain boundary — persistence operations, storage-agnostic
protocol BookmarkRepositoryProtocol {
    func save(_ articles: [Article])
    func load() -> [Article]
}

// Data layer — swap for CoreData or Realm here without touching BookmarkStore
final class UserDefaultsBookmarkRepository: BookmarkRepositoryProtocol {

    private let key = "saved_articles"

    func save(_ articles: [Article]) {
        guard let data = try? JSONEncoder().encode(articles) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    func load() -> [Article] {
        guard
            let data = UserDefaults.standard.data(forKey: key),
            let articles = try? JSONDecoder().decode([Article].self, from: data)
        else { return [] }
        return articles
    }
}
