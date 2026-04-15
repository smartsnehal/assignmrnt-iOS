//
//  TrendingCard.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct TrendingCard: View {

    let article: Article
    let rank: Int
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var cardWidth: CGFloat {
        sizeClass == .regular ? 260 : 200
    }

    private var imageHeight: CGFloat {
        sizeClass == .regular ? 140 : 110
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                AsyncImage(url: URL(string: article.imageUrl ?? "")) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                            .transition(.opacity)
                    default:
                        Rectangle().fill(Color(.systemGray4))
                            .overlay(Image(systemName: "photo").foregroundStyle(.tertiary))
                    }
                }
                .frame(width: cardWidth, height: imageHeight)
                .clipped()

                // rank badge
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                        .font(.caption2)
                    Text("#\(rank)")
                        .font(.caption2.bold())
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.orange)
                .clipShape(Capsule())
                .padding(8)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(article.title)
                    .font(.caption.bold())
                    .lineLimit(2)
                    .foregroundStyle(.primary)

                Text(article.source)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(10)
        }
        .frame(width: cardWidth)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(.separator), lineWidth: 0.5)
        )
    }
}
