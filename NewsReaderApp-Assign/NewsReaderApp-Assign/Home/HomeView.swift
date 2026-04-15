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
    @AppStorage("selectedLanguage") private var selectedLanguageCode = AppLanguage.english.rawValue
    @State private var showLanguagePicker = false

    private var currentLanguage: AppLanguage {
        AppLanguage(rawValue: selectedLanguageCode) ?? .english
    }

    private func columns(for availableWidth: CGFloat) -> [GridItem] {
        let minCardWidth: CGFloat = sizeClass == .regular ? 280 : 240
        let maxColumns = sizeClass == .regular ? 4 : 2
        let count = max(1, min(maxColumns, Int((availableWidth + 16) / (minCardWidth + 16))))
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
                    .safeAreaInset(edge: .top, spacing: 0) {
                        if vm.isOffline {
                            offlineBanner
                        }
                    }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: vm.isLoading)
        .animation(.easeInOut(duration: 0.25), value: vm.articles.isEmpty)
        .animation(.easeInOut(duration: 0.3), value: vm.isOffline)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                brandLogo
            }
        }
        .toolbarBackground(.orange, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showLanguagePicker = true
                } label: {
                    HStack(spacing: 4) {
                        Text(currentLanguage.flag)
                        Image(systemName: "chevron.down")
                            .font(.caption2.weight(.semibold))
                    }
                }
            }
        }
        .sheet(isPresented: $showLanguagePicker) {
            LanguagePickerView()
                .presentationDetents(sizeClass == .regular ? [.medium, .large] : [.medium])
                .presentationDragIndicator(.visible)
        }
        .onAppear { vm.load() }
    }

    // MARK: - Offline banner

    private var offlineBanner: some View {
        HStack(spacing: 6) {
            Image(systemName: "wifi.slash")
            Text("You're offline — showing cached articles")
                .font(.caption.weight(.medium))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Color.secondary)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - Brand logo in nav bar

    private var brandLogo: some View {
        HStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.brand)
                    .frame(width: 26, height: 26)
                Text("N")
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
            }
            Text("GLOBAL")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .kerning(1.5)
        }
    }

    // MARK: - Feed

    private var mainFeed: some View {
        GeometryReader { proxy in
            let contentWidth = min(proxy.size.width, sizeClass == .regular ? 1200 : .infinity)
            let horizontalInset = sizeClass == .regular ? 24.0 : 0.0
            let gridColumns = columns(for: contentWidth - (horizontalInset * 2))

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    Section {
                        // Hero headline
                        VStack(alignment: .leading, spacing: 4) {
                            Text("What's new")
                                .font(.system(size: 32, weight: .black))
                                .foregroundStyle(.primary)
                            Text("today?")
                                .font(.system(size: 32, weight: .black))
                                .foregroundStyle(Color.brand)
                        }
                        .padding(.horizontal)
                        .padding(.top, 16)
                        .padding(.bottom, 8)

                        if !vm.trendingArticles.isEmpty {
                            trendingCarousel
                                .padding(.top, 4)
                        }

                        HStack {
                            Text("Latest")
                                .font(.title3.bold())
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        .padding(.bottom, 4)

                        LazyVGrid(columns: gridColumns, spacing: 16) {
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
                                    .gridCellColumns(gridColumns.count)
                            }
                        }
                        .padding()

                    } header: {
                        categoryFilterStrip
                            .background(Color(.systemBackground))
                    }
                }
            }
            .frame(maxWidth: contentWidth, alignment: .topLeading)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, horizontalInset)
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
                        Text(category.displayName)
                            .font(.subheadline.weight(vm.selectedCategory == category ? .semibold : .regular))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(vm.selectedCategory == category ? Color.brand : Color(.systemGray6))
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
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(Color.brand)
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
