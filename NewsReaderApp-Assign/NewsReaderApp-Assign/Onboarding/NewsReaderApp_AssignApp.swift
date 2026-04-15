//
//  NewsReaderApp_AssignApp.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

@main
struct NewsReaderApp_AssignApp: App {

    @StateObject private var bookmarkStore = BookmarkStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(bookmarkStore)
        }
    }
}
