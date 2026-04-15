# NewsReaderApp

News reader app built with SwiftUI + Combine. Fetches articles from NewsAPI, supports search, bookmarks, and infinite scroll.

---

## Requirements

- Xcode 15+
- iOS 17+
- A NewsAPI key (free at newsapi.org)

## Getting Started

1. Open `NewsReaderApp-Assign.xcodeproj`
2. Drop your API key in `APIConfig.swift`
3. Run on simulator or device

No third-party dependencies.

> Free NewsAPI keys only work on simulator/localhost and cap at 100 requests/day.

---

## Architecture

MVVM + Combine. Views observe ViewModels, ViewModels talk to the service layer through a protocol.

```
View → ViewModel → NewsServiceProtocol → NewsService (URLSession)
```

`BookmarkStore` sits outside the ViewModel layer as a shared `ObservableObject` injected at the app root — it needs to be accessible from both `DetailView` and `BookmarksView`, so it lives in the environment.

Navigation is a plain `TabView` with three independent `NavigationStack`s (Home, Search, Bookmarks). Tried a Coordinator pattern first but it was overkill for three tabs.

---

## Folder structure

```
Article.swift          domain model
DTOs.swift             API response types, mapped to Article
APIConfig.swift        API key
NewsService.swift      networking

NewsReaderApp-Assign/
  HomeViewModel / HomeView / NewsCard
  SearchViewModel / SearchView
  DetailView
  BookmarkStore / BookmarksView
  RootView
  NewsReaderApp_AssignApp
```

---

## A few things worth noting

**Article ID** — uses `"\(source)-\(title)-\(publishedAt)"` instead of `UUID()`. A new UUID on every decode breaks ForEach diffing when the list refreshes and messes up bookmark matching after a Codable round-trip.

**API key in header** — sent as `X-Api-Key` instead of a query param. Query params end up in logs.

**Pagination** — uses `totalResults` from the API response to know when to stop, not an empty-page check. Empty-page breaks when total is a multiple of page size.

**Bookmarks** — stored in UserDefaults as JSON. Simple enough for a flat list of Codable structs; didn't need CoreData here.

---

## Testing

`NewsServiceProtocol` makes it easy to inject a mock:

```swift
final class MockNewsService: NewsServiceProtocol {
    var stubbedArticles: [Article] = []

    func fetchNews(category: String, page: Int) -> AnyPublisher<(articles: [Article], total: Int), Error> {
        Just((stubbedArticles, stubbedArticles.count))
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func searchNews(query: String) -> AnyPublisher<[Article], Error> {
        Just(stubbedArticles).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
}
```

Worth testing: pagination stops at `totalResults`, search clears on empty query, bookmark toggle persists across store reinit.
