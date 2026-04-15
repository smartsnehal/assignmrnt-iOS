//
//  BookmarkStore.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//
import SwiftUI
import Foundation
import Combine

final class BookmarkStore: ObservableObject {

    @Published var items: [Article] = []

    func toggle(_ article: Article) {
        if items.contains(article) {
            items.removeAll { $0 == article }
        } else {
            items.append(article)
        }
    }
}
