//
//  ArticleCache.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation

// Lightweight UserDefaults cache for page-1 headlines.
// Keyed by "category_language" so each combination is cached independently.
final class ArticleCache {

    private let defaults = UserDefaults.standard
    private let prefix = "article_cache_"

    func save(_ articles: [Article], for key: String) {
        guard let data = try? JSONEncoder().encode(articles) else { return }
        defaults.set(data, forKey: prefix + key)
    }

    func load(for key: String) -> [Article]? {
        guard
            let data = defaults.data(forKey: prefix + key),
            let articles = try? JSONDecoder().decode([Article].self, from: data),
            !articles.isEmpty
        else { return nil }
        return articles
    }

    func cacheKey(category: String, language: String) -> String {
        "\(category)_\(language)"
    }
}
