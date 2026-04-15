# N GLOBAL - News Reader App

A production-style SwiftUI news app built with MVVM, protocol-oriented boundaries, and zero third-party dependencies.

## Tech Stack

- `SwiftUI` for UI composition
- `Combine` for reactive view models
- `MVVM` with protocol-driven repositories/services
- `WKWebView` for in-app article reading
- `UserDefaults` for bookmarks and offline cache
- `NewsAPI` as remote data source

## Platform Requirements

- iOS 17.0+
- Xcode 15+
- Swift 5.9+

## Setup

1. Open `NewsReaderApp-Assign.xcodeproj` in Xcode.
2. Set your API key in `NewsReaderApp-Assign/News/APIConfig.swift`.
3. Build and run on simulator or device.

```swift
static let apiKey = "YOUR_KEY_HERE"
```

> Free NewsAPI keys are typically limited to development environments and low daily quotas.

## Product Highlights

### Home Feed
- Hero section with "What's new today?"
- Category filter strip with sticky header behavior
- Infinite scrolling with `totalResults`-aware pagination
- Pull-to-refresh and clear empty/error/loading states
- Offline banner when cached content is shown

### Trending
- Horizontal carousel for top-ranked items
- Rank badges and compact card layout
- iPad-adaptive card sizing for better spatial balance

### Search
- Debounced query handling
- Empty query short-circuit (no network call)
- Clean result states with article drill-down
- iPad-optimized list width for readability

### Article Detail
- Async hero image and metadata (source, reading time, date)
- Bookmark and share actions in navigation bar
- In-app web reading plus Safari fallback
- iPad-adaptive typography, spacing, and action layout

### Web Reader
- `WKWebView` navigation gestures enabled
- Loading progress indicator
- Toolbar actions: back, forward, reload
- URL loads only when changed (prevents redundant reloads)
- iPhone uses sheet-style presentation; iPad uses full-screen presentation

### Bookmarks
- Persisted with Codable + UserDefaults
- Swipe-to-delete support
- Shared store across tabs via environment injection
- iPad-optimized list width

### Onboarding and Localization
- First-launch onboarding gate via `@AppStorage`
- Language picker with persistent app language selection
- Feed/search updates based on selected language
- Onboarding scales for iPad layout proportions

## iPad Optimization Summary

The app now applies regular-width adaptations across major screens:

- Adaptive grid columns on Home (instead of fixed two-column behavior)
- Better content width management for feed, lists, and detail pages
- Improved sheet behavior and controls for language and web reader flows
- Full-screen article web reader on iPad for maximum content area
- iPad-aware sizing for trending cards and onboarding composition

## Architecture

The codebase follows layered responsibilities with protocol boundaries:

- **UI Layer:** SwiftUI views (`HomeView`, `SearchView`, `DetailView`, etc.)
- **Presentation Layer:** view models and state stores
- **Domain Contracts:** repository protocols
- **Data Layer:** concrete services/repositories (network + persistence)

This keeps networking and persistence isolated from view logic, and makes components testable in isolation.

## Project Structure

```text
NewsReaderApp-Assign/
|- NewsReaderApp-Assign/
|  |- Onboarding/
|  |- Home/
|  |- News/
|  |- Search/
|  |- Articles/
|  |- Bookmarks/
|  `- NewsReaderApp_AssignApp.swift
`- README.md
```

## Reliability and UX Decisions

- Stable article identity to avoid diffing/bookmark mismatches
- Header-based API key usage (`X-Api-Key`)
- Offline-first fallback from repository cache
- Limited cache scope to reduce stale persisted payloads
- Content states and transitions designed for network variability

## Testing Notes

The project is structured for layered testing:

- View models are testable via mocked repositories
- Repository logic is testable via mocked services
- Networking is testable using custom URL protocol interception
- Bookmark persistence is testable independently from UI

## Roadmap Ideas

- Add snapshot tests for key iPhone/iPad screens
- Add UI tests for onboarding and web reader navigation
- Improve offline cache invalidation strategy (TTL/versioning)
- Add in-app analytics and feature flags for experiments
