//
//  BookmarksView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI
import Foundation
import Combine

struct BookmarksView: View {

    @StateObject var store = BookmarkStore()

    var body: some View {
        List(store.items) { article in
            Text(article.title)
        }
    }
}
