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
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(error)
                } actions: {
                    Button("Try Again") { vm.load() }
                        .buttonStyle(.bordered)
                }
                .transition(.opacity)
            }

            if !vm.isLoading && vm.errorMessage == nil && vm.articles.isEmpty {
                ContentUnavailableView("No Articles", systemImage: "newspaper")
                    .transition(.opacity)
            }

            if !vm.articles.isEmpty {
                mainFeed
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: vm.isLoading)
        .animation(.easeInOut(duration: 0.25), value: vm.articles.isEmpty)
        .navigationTitle("Today's News")
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear { vm.load() }
    }

    // MARK: - Feed

    private var mainFeed: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                Section {
                    if !vm.trendingArticles.isEmpty {
                        trendingCarousel
                            .padding(.top, 12)
                    }

                    Text("Latest")
                        .font(.title3.bold())
                        .padding(.horizontal)
                        .padding(.top, 20)
                        .padding(.bottom, 4)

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

                } header: {
                    categoryFilterStrip
                        .background(Color(.systemBackground))
                }
            }
        }
        .refreshable { await vm.refresh() }
        .navigationDestination(for: Article.self) { article in
            DetailView(article: article)
        }
    }

    // MARK: - Category filter (pinned header)

    private var categoryFilterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(NewsCategory.allCases) { category in
                    Button {
                        vm.selectCategory(category)
                    } label: {
                        Label(category.displayName, systemImage: category.systemImage)
                            .font(.subheadline.weight(vm.selectedCategory == category ? .semibold : .regular))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(vm.selectedCategory == category ? Color.accentColor : Color(.systemGray6))
                            .foregroundStyle(vm.selectedCategory == category ? .white : .primary)
                            .clipShape(Capsule())
                    }
                    .animation(.easeInOut(duration: 0.15), value: vm.selectedCategory)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }

    // MARK: - Trending carousel

    private var trendingCarousel: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
                Text("Trending")
                    .font(.title3.bold())
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(vm.trendingArticles.enumerated()), id: \.element.id) { index, article in
                        NavigationLink(value: article) {
                            TrendingCard(article: article, rank: index + 1)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 4)
            }
        }
    }
}
