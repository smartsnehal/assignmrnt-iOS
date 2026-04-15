//
//  BookmarksView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct BookmarksView: View {

    @EnvironmentObject private var bookmarkStore: BookmarkStore
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        ZStack {
            if bookmarkStore.items.isEmpty {
                ContentUnavailableView(
                    "No Bookmarks",
                    systemImage: "bookmark.slash",
                    description: Text("Articles you bookmark will appear here.")
                )
                .transition(.opacity)
            } else {
                GeometryReader { proxy in
                    let maxListWidth = sizeClass == .regular ? min(proxy.size.width - 32, 900) : proxy.size.width

                    List {
                        ForEach(bookmarkStore.items) { article in
                            NavigationLink(value: article) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(article.title)
                                        .font(.headline)
                                        .lineLimit(2)
                                    HStack {
                                        Text(article.source)
                                        Spacer()
                                        Text(article.formattedDate)
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { bookmarkStore.toggle(bookmarkStore.items[$0]) }
                        }
                    }
                    .frame(maxWidth: maxListWidth)
                    .frame(maxWidth: .infinity)
                    .listStyle(.insetGrouped)
                    .navigationDestination(for: Article.self) { article in
                        DetailView(article: article)
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: bookmarkStore.items.isEmpty)
        .navigationTitle("Bookmarks")
    }
}
