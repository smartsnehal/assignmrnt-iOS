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
    @State private var showWebView = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AsyncImage(url: URL(string: article.imageUrl ?? "")) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .transition(.opacity)
                    case .failure:
                        placeholder
                    default:
                        placeholder
                            .overlay(ProgressView())
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .animation(.easeInOut(duration: 0.25), value: article.imageUrl)

                VStack(alignment: .leading, spacing: 8) {
                    Text(article.title)
                        .font(.title2.bold())

                    HStack {
                        Label(article.source, systemImage: "newspaper")
                            .foregroundStyle(Color.brand)
                        Spacer()
                        Label(article.readingTime, systemImage: "clock")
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
                    Button {
                        showWebView = true
                    } label: {
                        Label("Read Full Article", systemImage: "doc.text")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)

                    Link(destination: url) {
                        Label("Open in Safari", systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
            }
            .padding()
            // cap width for readability on iPad
            .frame(maxWidth: 700, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .sheet(isPresented: $showWebView) {
            if let url = article.articleURL {
                ArticleWebSheet(url: url)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    bookmarkStore.toggle(article)
                } label: {
                    Image(systemName: bookmarkStore.isBookmarked(article) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityLabel(bookmarkStore.isBookmarked(article) ? "Remove bookmark" : "Add bookmark")
                .symbolEffect(.bounce, value: bookmarkStore.isBookmarked(article))

                if let url = article.articleURL {
                    ShareLink(item: url) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Color(.systemGray5))
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
    }
}
