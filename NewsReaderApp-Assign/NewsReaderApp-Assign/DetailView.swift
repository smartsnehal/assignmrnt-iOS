//
//  DetailView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI
import Foundation
import Combine

struct DetailView: View {

    let article: Article

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {

                AsyncImage(url: URL(string: article.imageUrl ?? "")) { image in
                    image.resizable()
                } placeholder: {
                    Color.gray
                }

                Text(article.title)
                    .font(.title2.bold())

                Text(article.description ?? "")
            }
            .padding()
        }
    }
}
