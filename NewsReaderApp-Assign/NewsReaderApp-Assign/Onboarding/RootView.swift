//
//  RootView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct RootView: View {

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some View {
        if hasSeenOnboarding {
            mainTabs
        } else {
            OnboardingView()
                .transition(.opacity)
        }
    }

    private var mainTabs: some View {
        TabView {
            NavigationStack {
                HomeView()
            }
            .tabItem { Label("Home", systemImage: "newspaper") }

            NavigationStack {
                SearchView()
            }
            .tabItem { Label("Search", systemImage: "magnifyingglass") }

            NavigationStack {
                BookmarksView()
            }
            .tabItem { Label("Bookmarks", systemImage: "bookmark") }
        }
        .tint(Color.brand)
    }
}
