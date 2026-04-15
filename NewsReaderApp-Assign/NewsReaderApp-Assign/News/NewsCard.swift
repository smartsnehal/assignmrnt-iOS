//
//  NewsCard.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct NewsCard: View {

    let article: Article
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AsyncImage(url: URL(string: article.imageUrl ?? "")) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                default:
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundStyle(.tertiary)
                        )
                }
            }
            .frame(height: 180)
            .clipped()
            .animation(.easeInOut(duration: 0.2), value: article.imageUrl)

            VStack(alignment: .leading, spacing: 6) {
                Text(article.title)
                    .font(.headline)
                    .lineLimit(2)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .center, spacing: 4) {
                    // Accent dot + source
                    Circle()
                        .fill(Color.brand)
                        .frame(width: 6, height: 6)
                    Text(article.source)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.brand)
                        .lineLimit(1)

                    Spacer()

                    Text(article.readingTime)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("·")
                        .foregroundStyle(.secondary)

                    Text(article.formattedDate)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color(.separator), lineWidth: 0.5)
        )
        .shadow(
            color: colorScheme == .dark ? .clear : .black.opacity(0.07),
            radius: 6, x: 0, y: 2
        )
    }
}
