//
//  ArticleWebView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI
import WebKit

struct ArticleWebView: UIViewRepresentable {

    let url: URL
    @Binding var isLoading: Bool
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    @Binding var webView: WKWebView?

    func makeCoordinator() -> Coordinator {
        Coordinator(
            isLoading: $isLoading,
            canGoBack: $canGoBack,
            canGoForward: $canGoForward
        )
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        context.coordinator.webView = webView
        self.webView = webView
        context.coordinator.loadIfNeeded(url: url)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.webView = webView
        self.webView = webView
        context.coordinator.loadIfNeeded(url: url)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {

        @Binding var isLoading: Bool
        @Binding var canGoBack: Bool
        @Binding var canGoForward: Bool
        weak var webView: WKWebView?
        private var lastLoadedURL: URL?

        init(isLoading: Binding<Bool>, canGoBack: Binding<Bool>, canGoForward: Binding<Bool>) {
            _isLoading = isLoading
            _canGoBack = canGoBack
            _canGoForward = canGoForward
        }

        func loadIfNeeded(url: URL) {
            guard let webView, lastLoadedURL != url else { return }
            lastLoadedURL = url
            webView.load(URLRequest(url: url))
        }

        private func updateNavigationState(for webView: WKWebView) {
            canGoBack = webView.canGoBack
            canGoForward = webView.canGoForward
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            isLoading = true
            updateNavigationState(for: webView)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoading = false
            updateNavigationState(for: webView)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            isLoading = false
            updateNavigationState(for: webView)
        }
    }
}

struct ArticleWebSheet: View {

    let url: URL
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var isLoading = true
    @State private var canGoBack = false
    @State private var canGoForward = false
    @State private var webViewController: WKWebView?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                ArticleWebView(
                    url: url,
                    isLoading: $isLoading,
                    canGoBack: $canGoBack,
                    canGoForward: $canGoForward,
                    webView: $webViewController
                )
                    .ignoresSafeArea(edges: .bottom)

                if isLoading {
                    ProgressView()
                        .padding(.top, 8)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        webViewController?.goBack()
                    } label: {
                        Image(systemName: "chevron.backward")
                    }
                    .disabled(!canGoBack)

                    Button {
                        webViewController?.goForward()
                    } label: {
                        Image(systemName: "chevron.forward")
                    }
                    .disabled(!canGoForward)

                    Button {
                        webViewController?.reload()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationCompactAdaptation(sizeClass == .regular ? .none : .automatic)
    }
}
