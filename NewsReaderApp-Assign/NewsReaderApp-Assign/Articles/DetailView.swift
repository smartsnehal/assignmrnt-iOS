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
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var showWebView = false

    private var isRegularWidth: Bool {
        sizeClass == .regular
    }

    private var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    private var contentMaxWidth: CGFloat {
        isRegularWidth ? 900 : .infinity
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: isRegularWidth ? 22 : 16) {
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
                        .font(isRegularWidth ? .largeTitle.bold() : .title2.bold())

                    ViewThatFits(in: .horizontal) {
                        HStack {
                            Label(article.source, systemImage: "newspaper")
                                .foregroundStyle(Color.brand)
                            Spacer()
                            Label(article.readingTime, systemImage: "clock")
                            Label(article.formattedDate, systemImage: "calendar")
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Label(article.source, systemImage: "newspaper")
                                .foregroundStyle(Color.brand)
                            HStack(spacing: 14) {
                                Label(article.readingTime, systemImage: "clock")
                                Label(article.formattedDate, systemImage: "calendar")
                            }
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Divider()

                    Text(article.description ?? "No description available.")
                        .font(.body)
                        .lineSpacing(4)
                }

                if let url = article.articleURL {
                    Group {
                        if isRegularWidth {
                            HStack(spacing: 12) {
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
                        } else {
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
                }
            }
            .padding(isRegularWidth ? 24 : 16)
            // cap width for readability on iPad
            .frame(maxWidth: contentMaxWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .sheet(
            isPresented: Binding(
                get: { showWebView && !isPad },
                set: { showWebView = $0 }
            )
        ) {
            if let url = article.articleURL {
                ArticleWebSheet(url: url)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
        .fullScreenCover(
            isPresented: Binding(
                get: { showWebView && isPad },
                set: { showWebView = $0 }
            )
        ) {
            if let url = article.articleURL {
                ArticleWebSheet(url: url)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.orange, for: .navigationBar)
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
