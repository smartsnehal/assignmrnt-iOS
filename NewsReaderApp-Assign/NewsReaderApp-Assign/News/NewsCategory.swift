//
//  NewsCategory.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

enum NewsCategory: String, CaseIterable, Identifiable {
    case general, business, entertainment, health, science, sports, technology

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .general:       return "For You"
        case .business:      return "Business"
        case .entertainment: return "Entertainment"
        case .health:        return "Health"
        case .science:       return "Science"
        case .sports:        return "Sports"
        case .technology:    return "Tech"
        }
    }

    var systemImage: String {
        switch self {
        case .general:       return "newspaper"
        case .business:      return "chart.bar.fill"
        case .entertainment: return "popcorn.fill"
        case .health:        return "heart.fill"
        case .science:       return "flask.fill"
        case .sports:        return "sportscourt.fill"
        case .technology:    return "cpu.fill"
        }
    }
}
