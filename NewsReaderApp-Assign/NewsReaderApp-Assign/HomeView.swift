//
//  HomeView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct HomeView: View {

    @StateObject private var vm = HomeViewModel()

    var body: some View {
        Group {
            if vm.articles.isEmpty && vm.isLoading {
                ProgressView("Loading…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = vm.errorMessage, vm.articles.isEmpty {
                ContentUnavailableView(
                    "Failed to Load",
                    systemImage: "exclamationmark.triangle",
                    description: Text(error)
                )
            } else if vm.articles.isEmpty {
                ContentUnavailableView("No Articles", systemImage: "newspaper")
            } else {
                articleList
            }
        }
        .navigationTitle("Today's News")
        .onAppear { vm.load() }
    }

    private var articleList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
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
                }
            }
            .padding()
        }
        .navigationDestination(for: Article.self) { article in
            DetailView(article: article)
        }
    }
}
