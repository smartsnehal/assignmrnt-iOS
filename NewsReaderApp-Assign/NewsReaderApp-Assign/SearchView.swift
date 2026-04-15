//
//  SearchView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI
import Foundation

struct SearchView: View {

    @StateObject var vm = SearchViewModel()
    @EnvironmentObject var coordinator: AppCoordinator

    var body: some View {

        List(vm.results) { article in
            Text(article.title)
                .onTapGesture {
                    coordinator.push(.detail(article))
                }
        }
        .searchable(text: $vm.query)
        .navigationTitle("Search")
    }
}
