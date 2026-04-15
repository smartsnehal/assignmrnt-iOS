//
//  HomeView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct HomeView: View {

    @StateObject private var vm = HomeViewModel()
    @Environment(\.horizontalSizeClass) private var sizeClass

    // 2-column grid on iPad, single column on iPhone
    private var columns: [GridItem] {
        let count = sizeClass == .regular ? 2 : 1
        return Array(repeating: GridItem(.flexible(), spacing: 16), count: count)
    }

    var body: some View {
        ZStack {
            if vm.articles.isEmpty && vm.isLoading {
                ProgressView("Loading…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
            }

            if let error = vm.errorMessage, vm.articles.isEmpty {
                ContentUnavailableView(
                    "Failed to Load",
                    systemImage: "exclamationmark.triangle",
                    description: Text(error)
                )
                .transition(.opacity)
            }

            if !vm.isLoading && vm.errorMessage == nil && vm.articles.isEmpty {
                ContentUnavailableView("No Articles", systemImage: "newspaper")
                    .transition(.opacity)
            }

            if !vm.articles.isEmpty {
                articleList
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: vm.isLoading)
        .animation(.easeInOut(duration: 0.25), value: vm.articles.isEmpty)
        .navigationTitle("Today's News")
        .onAppear { vm.load() }
    }

    private var articleList: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(vm.articles) { article in
                    NavigationLink(value: article) {
                        NewsCard(article: article)
                    }
                    .buttonStyle(.plain)
                    .onAppear { vm.loadMoreIfNeeded(after: article) }
                }

                if vm.isLoading {
                    ProgressView()
                        .padding(.vertical, 8)
                        .gridCellColumns(sizeClass == .regular ? 2 : 1)
                }
            }
            .padding()
        }
        .navigationDestination(for: Article.self) { article in
            DetailView(article: article)
        }
    }
}
