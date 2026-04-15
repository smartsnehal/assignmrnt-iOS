//
//  SearchView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct SearchView: View {

    @StateObject private var vm = SearchViewModel()
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var isQueryEmpty: Bool {
        vm.query.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        ZStack {
            if isQueryEmpty {
                ContentUnavailableView(
                    "Search for News",
                    systemImage: "magnifyingglass",
                    description: Text("Type a keyword to find articles.")
                )
                .transition(.opacity)
            }

            if !isQueryEmpty && vm.isLoading {
                ProgressView("Searching…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
            }

            if !isQueryEmpty && !vm.isLoading && vm.results.isEmpty {
                ContentUnavailableView.search(text: vm.query)
                    .transition(.opacity)
            }

            if !vm.results.isEmpty {
                GeometryReader { proxy in
                    let maxListWidth = sizeClass == .regular ? min(proxy.size.width - 32, 900) : proxy.size.width

                    List(vm.results) { article in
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
        .animation(.easeInOut(duration: 0.2), value: isQueryEmpty)
        .animation(.easeInOut(duration: 0.2), value: vm.isLoading)
        .animation(.easeInOut(duration: 0.2), value: vm.results.isEmpty)
        .searchable(text: $vm.query, prompt: "Search articles…")
        .navigationTitle("Search")
    }
}
