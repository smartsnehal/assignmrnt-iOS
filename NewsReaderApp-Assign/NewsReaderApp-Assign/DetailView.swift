//
//  DetailView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct DetailView: View {

    let article: Article
    @EnvironmentObject private var bookmarkStore: BookmarkStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AsyncImage(url: URL(string: article.imageUrl ?? "")) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 8) {
                    Text(article.title)
                        .font(.title2.bold())

                    HStack {
                        Label(article.source, systemImage: "newspaper")
                        Spacer()
                        Label(article.formattedDate, systemImage: "calendar")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Divider()

                    Text(article.description ?? "No description available.")
                        .font(.body)
                        .lineSpacing(4)
                }

                if let url = article.articleURL {
                    Link(destination: url) {
                        Label("Open in Safari", systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    bookmarkStore.toggle(article)
                } label: {
                    Image(systemName: bookmarkStore.isBookmarked(article) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityLabel(bookmarkStore.isBookmarked(article) ? "Remove bookmark" : "Add bookmark")

                if let url = article.articleURL {
                    ShareLink(item: url) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }
}
