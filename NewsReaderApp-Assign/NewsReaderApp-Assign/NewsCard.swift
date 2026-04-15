//
//  NewsCard.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI
import Foundation

struct NewsCard: View {

    let article: Article

    var body: some View {
        VStack(alignment: .leading) {

            AsyncImage(url: URL(string: article.imageUrl ?? "")) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.gray
            }
            .frame(height: 180)
            .clipped()

            Text(article.title)
                .font(.headline)
                .lineLimit(2)
        }
    }
}
