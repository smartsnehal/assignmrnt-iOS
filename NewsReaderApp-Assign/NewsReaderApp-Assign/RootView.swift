//
//  RootView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI
import SwiftData

struct RootView: View {

    @EnvironmentObject var coordinator: AppCoordinator

    var body: some View {
        NavigationStack(path: $coordinator.path) {

            HomeView()

                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .detail(let article):
                        DetailView(article: article)
                    case .search:
                        SearchView()
                    case .bookmarks:
                        BookmarksView()
                    }
                }
        }
    }
}
