//
//  HomeView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI
import Foundation
import Combine

struct HomeView: View {

    @StateObject var vm = HomeViewModel()
    @EnvironmentObject var coordinator: AppCoordinator

    var body: some View {

        ScrollView {
            VStack(alignment: .leading) {

                Text("WHAT’S NEW TODAY?")
                    .font(.largeTitle.bold())

                Button("Search") {
                    coordinator.push(.search)
                }

                LazyVStack {
                    ForEach(vm.articles) { article in
                        NewsCard(article: article)
                            .onTapGesture {
                                coordinator.push(.detail(article))
                            }
                    }
                }
            }
            .padding()
        }
        .onAppear { vm.load() }
    }
}
