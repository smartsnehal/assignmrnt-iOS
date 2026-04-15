//
//  NewsReaderApp_AssignTests.swift
//  NewsReaderApp-AssignTests
//
//  Created by snehal on 15/04/26.
//

import XCTest
import Combine
@testable import NewsReaderApp_Assign

// MARK: - Test helpers

private func makeArticle(
    title: String = "Test Article",
    source: String = "BBC News",
    publishedAt: String = "2024-04-15T10:00:00Z",
    url: String = "https://bbc.com/test"
) -> Article {
    Article(
        title: title,
        description: "Some description",
        imageUrl: nil,
        url: url,
        source: source,
        publishedAt: publishedAt,
        category: "general"
    )
}

// MARK: - Mock: NewsRepositoryProtocol (used by ViewModel tests)

final class MockNewsRepository: NewsRepositoryProtocol {
    var stubbedArticles: [Article] = []
    var stubbedTotal: Int = 0
    var stubbedError: Error?

    private(set) var fetchCallCount = 0
    private(set) var searchCallCount = 0
    private(set) var lastFetchPage = 0
    private(set) var lastFetchCategory = ""
    private(set) var lastFetchLanguage = ""
    private(set) var lastSearchQuery = ""
    private(set) var lastSearchLanguage = ""

    func fetchHeadlines(category: String, page: Int, language: String) -> AnyPublisher<(articles: [Article], total: Int), Error> {
        fetchCallCount += 1
        lastFetchPage = page
        lastFetchCategory = category
        lastFetchLanguage = language
        if let error = stubbedError {
            return Fail(error: error).eraseToAnyPublisher()
        }
        return Just((stubbedArticles, stubbedTotal))
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func search(query: String, language: String) -> AnyPublisher<[Article], Error> {
        searchCallCount += 1
        lastSearchQuery = query
        lastSearchLanguage = language
        if let error = stubbedError {
            return Fail(error: error).eraseToAnyPublisher()
        }
        return Just(stubbedArticles)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

// MARK: - Mock: NewsServiceProtocol (used by DefaultNewsRepository tests)

final class MockNewsService: NewsServiceProtocol {
    var stubbedArticles: [Article] = []
    var stubbedTotal: Int = 0
    var stubbedError: Error?

    private(set) var fetchCallCount = 0
    private(set) var lastCategory = ""
    private(set) var lastPage = 0
    private(set) var lastLanguage = ""

    func fetchNews(category: String, page: Int, language: String) -> AnyPublisher<(articles: [Article], total: Int), Error> {
        fetchCallCount += 1
        lastCategory = category
        lastPage = page
        lastLanguage = language
        if let error = stubbedError {
            return Fail(error: error).eraseToAnyPublisher()
        }
        return Just((stubbedArticles, stubbedTotal))
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func searchNews(query: String, language: String) -> AnyPublisher<[Article], Error> {
        if let error = stubbedError {
            return Fail(error: error).eraseToAnyPublisher()
        }
        return Just(stubbedArticles)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

// MARK: - Mock: BookmarkRepositoryProtocol (used by BookmarkStore tests)

final class MockBookmarkRepository: BookmarkRepositoryProtocol {
    var stored: [Article] = []
    private(set) var saveCallCount = 0

    func save(_ articles: [Article]) {
        stored = articles
        saveCallCount += 1
    }

    func load() -> [Article] { stored }
}

// MARK: - Mock: URLProtocol (used by networking tests)

final class MockURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

// MARK: - HomeViewModel tests

final class HomeViewModelTests: XCTestCase {

    var repository: MockNewsRepository!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        repository = MockNewsRepository()
        cancellables = []
    }

    override func tearDown() {
        cancellables = nil
        super.tearDown()
    }

    func test_load_populatesArticles() {
        repository.stubbedArticles = [makeArticle(), makeArticle(title: "Second")]
        repository.stubbedTotal = 2
        let vm = HomeViewModel(repository: repository)

        let exp = expectation(description: "articles populated")
        vm.$articles.filter { !$0.isEmpty }.first()
            .sink { _ in exp.fulfill() }
            .store(in: &cancellables)

        vm.load()
        wait(for: [exp], timeout: 1)

        XCTAssertEqual(vm.articles.count, 2)
        XCTAssertNil(vm.errorMessage)
        XCTAssertFalse(vm.isLoading)
    }

    func test_load_onError_setsErrorMessage() {
        repository.stubbedError = URLError(.notConnectedToInternet)
        let vm = HomeViewModel(repository: repository)

        let exp = expectation(description: "error set")
        vm.$errorMessage.compactMap { $0 }.first()
            .sink { _ in exp.fulfill() }
            .store(in: &cancellables)

        vm.load()
        wait(for: [exp], timeout: 1)

        XCTAssertNotNil(vm.errorMessage)
        XCTAssertTrue(vm.articles.isEmpty)
        XCTAssertFalse(vm.isLoading)
    }

    func test_load_resetsArticlesOnReload() {
        repository.stubbedArticles = [makeArticle()]
        repository.stubbedTotal = 1
        let vm = HomeViewModel(repository: repository)

        let first = expectation(description: "first load")
        vm.$articles.filter { !$0.isEmpty }.first()
            .sink { _ in first.fulfill() }
            .store(in: &cancellables)
        vm.load()
        wait(for: [first], timeout: 1)

        let second = expectation(description: "second load")
        // dropFirst skips current non-empty value delivered immediately on subscription
        vm.$articles.filter { !$0.isEmpty }.dropFirst().first()
            .sink { _ in second.fulfill() }
            .store(in: &cancellables)
        vm.load()
        wait(for: [second], timeout: 1)

        XCTAssertEqual(vm.articles.count, 1)
        XCTAssertEqual(repository.fetchCallCount, 2)
    }

    func test_loadMore_fetchesNextPage() {
        let page1 = (0..<20).map { makeArticle(title: "Article \($0)") }
        repository.stubbedArticles = page1
        repository.stubbedTotal = 40
        let vm = HomeViewModel(repository: repository)

        let firstPage = expectation(description: "page 1")
        vm.$articles.filter { $0.count == 20 }.first()
            .sink { _ in firstPage.fulfill() }
            .store(in: &cancellables)
        vm.load()
        wait(for: [firstPage], timeout: 1)

        let secondPage = expectation(description: "page 2")
        vm.$articles.filter { $0.count == 40 }.first()
            .sink { _ in secondPage.fulfill() }
            .store(in: &cancellables)
        vm.loadMoreIfNeeded(after: vm.articles.last!)
        wait(for: [secondPage], timeout: 1)

        XCTAssertEqual(repository.lastFetchPage, 2)
    }

    func test_trendingArticles_populatedFromFirstPage() {
        repository.stubbedArticles = (0..<10).map { makeArticle(title: "Article \($0)") }
        repository.stubbedTotal = 10
        let vm = HomeViewModel(repository: repository)

        let exp = expectation(description: "trending set")
        vm.$trendingArticles.filter { !$0.isEmpty }.first()
            .sink { _ in exp.fulfill() }
            .store(in: &cancellables)

        vm.load()
        wait(for: [exp], timeout: 1)

        XCTAssertEqual(vm.trendingArticles.count, 5)
    }

    func test_trendingArticles_clearedOnCategorySwitch() {
        repository.stubbedArticles = (0..<5).map { makeArticle(title: "Article \($0)") }
        repository.stubbedTotal = 5
        let vm = HomeViewModel(repository: repository)

        let loaded = expectation(description: "loaded")
        vm.$trendingArticles.filter { !$0.isEmpty }.first()
            .sink { _ in loaded.fulfill() }
            .store(in: &cancellables)
        vm.load()
        wait(for: [loaded], timeout: 1)

        // switching category should clear and reload trending
        let reloaded = expectation(description: "reloaded after category switch")
        // dropFirst skips current non-empty trending already delivered on subscription
        vm.$trendingArticles.filter { !$0.isEmpty }.dropFirst().first()
            .sink { _ in reloaded.fulfill() }
            .store(in: &cancellables)
        vm.selectCategory(.sports)
        wait(for: [reloaded], timeout: 1)

        XCTAssertFalse(vm.trendingArticles.isEmpty)
    }

    func test_selectCategory_passesCorrectCategoryToRepository() {
        repository.stubbedArticles = [makeArticle()]
        repository.stubbedTotal = 1
        let vm = HomeViewModel(repository: repository)

        let exp = expectation(description: "sports loaded")
        vm.$articles.filter { !$0.isEmpty }.first()
            .sink { _ in exp.fulfill() }
            .store(in: &cancellables)

        vm.selectCategory(.sports)
        wait(for: [exp], timeout: 1)

        XCTAssertEqual(repository.lastFetchCategory, "sports")
    }

    func test_selectSameCategory_doesNotRefetch() {
        repository.stubbedArticles = [makeArticle()]
        repository.stubbedTotal = 1
        let vm = HomeViewModel(repository: repository)

        let loaded = expectation(description: "initial load")
        vm.$articles.filter { !$0.isEmpty }.first()
            .sink { _ in loaded.fulfill() }
            .store(in: &cancellables)
        vm.load()
        wait(for: [loaded], timeout: 1)

        let countBefore = repository.fetchCallCount
        vm.selectCategory(.general) // already selected
        XCTAssertEqual(repository.fetchCallCount, countBefore)
    }

    func test_loadMore_doesNotFetchPastTotalResults() {
        repository.stubbedArticles = [makeArticle()]
        repository.stubbedTotal = 1
        let vm = HomeViewModel(repository: repository)

        let loaded = expectation(description: "loaded")
        vm.$articles.filter { !$0.isEmpty }.first()
            .sink { _ in loaded.fulfill() }
            .store(in: &cancellables)
        vm.load()
        wait(for: [loaded], timeout: 1)

        let countBefore = repository.fetchCallCount
        vm.loadMoreIfNeeded(after: vm.articles.last!)

        let noFetch = expectation(description: "no extra fetch")
        noFetch.isInverted = true
        vm.$articles.filter { $0.count > 1 }.first()
            .sink { _ in noFetch.fulfill() }
            .store(in: &cancellables)
        wait(for: [noFetch], timeout: 0.3)

        XCTAssertEqual(repository.fetchCallCount, countBefore)
    }
}

// MARK: - SearchViewModel tests

final class SearchViewModelTests: XCTestCase {

    var repository: MockNewsRepository!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        repository = MockNewsRepository()
        cancellables = []
    }

    override func tearDown() {
        cancellables = nil
        super.tearDown()
    }

    func test_emptyQuery_doesNotSearch() {
        let vm = SearchViewModel(repository: repository)
        vm.query = ""

        let exp = expectation(description: "no search")
        exp.isInverted = true
        vm.$results.filter { !$0.isEmpty }.first()
            .sink { _ in exp.fulfill() }
            .store(in: &cancellables)

        wait(for: [exp], timeout: 0.6)
        // SearchViewModel calls search(), not fetchHeadlines() — assert the right counter
        XCTAssertEqual(repository.searchCallCount, 0)
    }

    func test_search_populatesResults() {
        repository.stubbedArticles = [makeArticle(title: "Swift 6 released")]
        let vm = SearchViewModel(repository: repository)

        let exp = expectation(description: "results arrived")
        vm.$results.filter { !$0.isEmpty }.first()
            .sink { _ in exp.fulfill() }
            .store(in: &cancellables)

        vm.query = "swift"
        wait(for: [exp], timeout: 1)

        XCTAssertEqual(vm.results.count, 1)
        XCTAssertFalse(vm.isLoading)
    }

    func test_clearingQuery_clearsResults() {
        repository.stubbedArticles = [makeArticle()]
        let vm = SearchViewModel(repository: repository)

        let gotResults = expectation(description: "results")
        vm.$results.filter { !$0.isEmpty }.first()
            .sink { _ in gotResults.fulfill() }
            .store(in: &cancellables)
        vm.query = "swift"
        wait(for: [gotResults], timeout: 1)

        let cleared = expectation(description: "cleared")
        // dropFirst skips current [article] delivered on subscription;
        // filter then catches the [] when query is cleared.
        vm.$results.dropFirst().filter { $0.isEmpty }.first()
            .sink { _ in cleared.fulfill() }
            .store(in: &cancellables)
        vm.query = ""
        wait(for: [cleared], timeout: 1)

        XCTAssertTrue(vm.results.isEmpty)
        XCTAssertFalse(vm.isLoading)
    }
}

// MARK: - DefaultNewsRepository tests

final class DefaultNewsRepositoryTests: XCTestCase {

    var service: MockNewsService!
    var repository: DefaultNewsRepository!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        service = MockNewsService()
        repository = DefaultNewsRepository(service: service)
        cancellables = []
    }

    override func tearDown() {
        cancellables = nil
        super.tearDown()
    }

    func test_fetchHeadlines_delegatesToService() {
        service.stubbedArticles = [makeArticle()]
        service.stubbedTotal = 1

        let exp = expectation(description: "fetched")
        repository.fetchHeadlines(category: "technology", page: 2, language: "en")
            .sink(receiveCompletion: { _ in exp.fulfill() }, receiveValue: { _ in })
            .store(in: &cancellables)
        wait(for: [exp], timeout: 1)

        XCTAssertEqual(service.lastCategory, "technology")
        XCTAssertEqual(service.lastPage, 2)
        XCTAssertEqual(service.lastLanguage, "en")
        XCTAssertEqual(service.fetchCallCount, 1)
    }

    func test_search_delegatesToService() {
        service.stubbedArticles = [makeArticle()]

        let exp = expectation(description: "searched")
        var results: [Article] = []
        repository.search(query: "bitcoin", language: "en")
            .sink(receiveCompletion: { _ in exp.fulfill() }, receiveValue: { results = $0 })
            .store(in: &cancellables)
        wait(for: [exp], timeout: 1)

        XCTAssertEqual(results.count, 1)
    }

    func test_propagatesServiceError() {
        service.stubbedError = URLError(.timedOut)

        let exp = expectation(description: "error")
        var failed = false
        repository.fetchHeadlines(category: "general", page: 1, language: "en")
            .sink(
                receiveCompletion: { if case .failure = $0 { failed = true }; exp.fulfill() },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        wait(for: [exp], timeout: 1)

        XCTAssertTrue(failed)
    }
}

// MARK: - BookmarkStore tests

final class BookmarkStoreTests: XCTestCase {

    func test_toggle_addsArticle() {
        let repo = MockBookmarkRepository()
        let store = BookmarkStore(repository: repo)
        let article = makeArticle()

        store.toggle(article)

        XCTAssertTrue(store.isBookmarked(article))
        XCTAssertEqual(store.items.count, 1)
        XCTAssertEqual(repo.saveCallCount, 1)
    }

    func test_toggle_removesIfAlreadyBookmarked() {
        let repo = MockBookmarkRepository()
        let store = BookmarkStore(repository: repo)
        let article = makeArticle()

        store.toggle(article)
        store.toggle(article)

        XCTAssertFalse(store.isBookmarked(article))
        XCTAssertTrue(store.items.isEmpty)
        XCTAssertEqual(repo.saveCallCount, 2)
    }

    func test_init_loadsFromRepository() {
        let repo = MockBookmarkRepository()
        repo.stored = [makeArticle(title: "Saved")]

        let store = BookmarkStore(repository: repo)

        XCTAssertEqual(store.items.count, 1)
        XCTAssertEqual(store.items.first?.title, "Saved")
    }

    func test_toggle_persistsToRepository() {
        let repo = MockBookmarkRepository()
        let store = BookmarkStore(repository: repo)
        let article = makeArticle(title: "Persisted")

        store.toggle(article)

        XCTAssertEqual(repo.stored.first?.title, "Persisted")
    }
}

// MARK: - UserDefaultsBookmarkRepository tests

final class UserDefaultsBookmarkRepositoryTests: XCTestCase {

    let key = "saved_articles"

    override func setUp() {
        super.setUp()
        UserDefaults.standard.removeObject(forKey: key)
    }

    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: key)
        super.tearDown()
    }

    func test_saveAndLoad_roundTrip() {
        let repo = UserDefaultsBookmarkRepository()
        let article = makeArticle(title: "Persisted")

        repo.save([article])
        let loaded = repo.load()

        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.title, "Persisted")
    }

    func test_load_returnsEmptyWhenNothingSaved() {
        let repo = UserDefaultsBookmarkRepository()
        XCTAssertTrue(repo.load().isEmpty)
    }

    func test_save_overwritesPreviousData() {
        let repo = UserDefaultsBookmarkRepository()
        repo.save([makeArticle(title: "First")])
        repo.save([makeArticle(title: "Second")])

        let loaded = repo.load()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.title, "Second")
    }
}

// MARK: - Networking (URLSession) tests

final class NewsServiceNetworkingTests: XCTestCase {

    var service: NewsService!
    var cancellables: Set<AnyCancellable>!

    override func setUp() {
        super.setUp()
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        service = NewsService(session: URLSession(configuration: config))
        cancellables = []
    }

    override func tearDown() {
        MockURLProtocol.handler = nil
        cancellables = nil
        super.tearDown()
    }

    func test_fetchNews_apiKeyInHeader_notInQuery() {
        var capturedRequest: URLRequest?
        MockURLProtocol.handler = { request in
            capturedRequest = request
            return (self.okResponse(), self.sampleJSON())
        }

        let exp = expectation(description: "request captured")
        service.fetchNews(category: "general", page: 1, language: "en")
            .sink(receiveCompletion: { _ in exp.fulfill() }, receiveValue: { _ in })
            .store(in: &cancellables)
        wait(for: [exp], timeout: 2)

        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "X-Api-Key"), APIConfig.apiKey)
        XCTAssertFalse(capturedRequest?.url?.query?.contains("apiKey") ?? false)
    }

    func test_fetchNews_urlContainsCategoryAndPage() {
        var capturedURL: URL?
        MockURLProtocol.handler = { request in
            capturedURL = request.url
            return (self.okResponse(), self.sampleJSON())
        }

        let exp = expectation(description: "url check")
        // Use language "en" so the service uses /top-headlines with category in query
        service.fetchNews(category: "technology", page: 3, language: "en")
            .sink(receiveCompletion: { _ in exp.fulfill() }, receiveValue: { _ in })
            .store(in: &cancellables)
        wait(for: [exp], timeout: 2)

        let query = capturedURL?.query ?? ""
        XCTAssertTrue(query.contains("category=technology"))
        XCTAssertTrue(query.contains("page=3"))
    }

    func test_fetchNews_decodesResponseCorrectly() {
        MockURLProtocol.handler = { _ in (self.okResponse(), self.sampleJSON()) }

        let exp = expectation(description: "decode")
        var decoded: (articles: [Article], total: Int)?
        service.fetchNews(category: "general", page: 1, language: "en")
            .sink(receiveCompletion: { _ in exp.fulfill() }, receiveValue: { decoded = $0 })
            .store(in: &cancellables)
        wait(for: [exp], timeout: 2)

        XCTAssertEqual(decoded?.total, 1)
        XCTAssertEqual(decoded?.articles.first?.title, "Test Article")
        XCTAssertEqual(decoded?.articles.first?.source, "BBC News")
    }

    func test_fetchNews_propagatesNetworkError() {
        MockURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) }

        let exp = expectation(description: "error")
        var failed = false
        service.fetchNews(category: "general", page: 1, language: "en")
            .sink(
                receiveCompletion: { if case .failure = $0 { failed = true }; exp.fulfill() },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        wait(for: [exp], timeout: 2)

        XCTAssertTrue(failed)
    }

    func test_searchNews_containsLanguageAndQuery() {
        var capturedURL: URL?
        MockURLProtocol.handler = { request in
            capturedURL = request.url
            return (self.okResponse(), self.sampleJSON())
        }

        let exp = expectation(description: "search url")
        service.searchNews(query: "bitcoin", language: "en")
            .sink(receiveCompletion: { _ in exp.fulfill() }, receiveValue: { _ in })
            .store(in: &cancellables)
        wait(for: [exp], timeout: 2)

        let query = capturedURL?.query ?? ""
        XCTAssertTrue(query.contains("language=en"))
        XCTAssertTrue(query.contains("q=bitcoin"))
    }

    func test_searchNews_nonEnglish_usesCorrectLanguageParam() {
        var capturedURL: URL?
        MockURLProtocol.handler = { request in
            capturedURL = request.url
            return (self.okResponse(), self.sampleJSON())
        }

        let exp = expectation(description: "french search url")
        service.searchNews(query: "football", language: "fr")
            .sink(receiveCompletion: { _ in exp.fulfill() }, receiveValue: { _ in })
            .store(in: &cancellables)
        wait(for: [exp], timeout: 2)

        let query = capturedURL?.query ?? ""
        XCTAssertTrue(query.contains("language=fr"))
        XCTAssertTrue(query.contains("q=football"))
    }

    func test_searchNews_emptyQuerySkipsNetwork() {
        var networkHit = false
        MockURLProtocol.handler = { _ in
            networkHit = true
            return (self.okResponse(), self.sampleJSON())
        }

        let exp = expectation(description: "empty query")
        service.searchNews(query: "   ", language: "en")
            .sink(receiveCompletion: { _ in exp.fulfill() }, receiveValue: { _ in })
            .store(in: &cancellables)
        wait(for: [exp], timeout: 1)

        XCTAssertFalse(networkHit)
    }

    // MARK: - Helpers

    private func okResponse() -> HTTPURLResponse {
        HTTPURLResponse(
            url: URL(string: "https://newsapi.org")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
    }

    private func sampleJSON() -> Data {
        """
        {
            "status": "ok",
            "totalResults": 1,
            "articles": [{
                "source": { "id": "bbc-news", "name": "BBC News" },
                "author": "BBC",
                "title": "Test Article",
                "description": "A test description",
                "url": "https://bbc.com/test",
                "urlToImage": "https://bbc.com/image.jpg",
                "publishedAt": "2024-04-15T10:00:00Z",
                "content": "Full content here"
            }]
        }
        """.data(using: .utf8)!
    }
}
