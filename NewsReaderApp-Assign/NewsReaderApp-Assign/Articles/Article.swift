//
//  Article.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation

struct Article: Identifiable, Codable, Hashable {
    let title: String
    let description: String?
    let imageUrl: String?
    let url: String?
    let source: String
    let publishedAt: String
    let category: String

    // stable id so ForEach doesn't re-render everything on each fetch
    var id: String { "\(source)-\(title)-\(publishedAt)" }

    var formattedDate: String {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = iso.date(from: publishedAt) {
            return Self.displayFormatter.string(from: date)
        }
        // fallback without fractional seconds
        let fallback = ISO8601DateFormatter()
        if let date = fallback.date(from: publishedAt) {
            return Self.displayFormatter.string(from: date)
        }
        return publishedAt
    }

    var articleURL: URL? {
        guard let url else { return nil }
        return URL(string: url)
    }

    // rough estimate — description is all we get from the free API (content is truncated to 200 chars)
    var readingTime: String {
        let words = (description ?? "").split(separator: " ").count
        let minutes = max(1, Int(ceil(Double(words) / 200.0)))
        return "\(minutes) min read"
    }

    private static let displayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()
}
