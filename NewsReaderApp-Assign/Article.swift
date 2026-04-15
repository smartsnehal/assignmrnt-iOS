//
//  Article.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation

struct Article: Identifiable, Codable, Hashable {
    let id = UUID()
    let title: String
    let description: String?
    let imageUrl: String?
    let source: String
    let publishedAt: String
    let category: String
}
