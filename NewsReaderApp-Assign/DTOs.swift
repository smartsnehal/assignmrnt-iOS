//
//  DTOs.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

struct NewsResponse: Decodable {
    let status: String
    let articles: [ArticleDTO]
}

struct ArticleDTO: Decodable {
    let source: SourceDTO
    let title: String
    let description: String?
    let urlToImage: String?
    let publishedAt: String
}

struct SourceDTO: Decodable {
    let name: String
}

extension ArticleDTO {
    func toDomain(category: String) -> Article {
        Article(
            title: title,
            description: description,
            imageUrl: urlToImage,
            source: source.name,
            publishedAt: publishedAt,
            category: category
        )
    }
}
