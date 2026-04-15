//
//  AppLanguage.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case english    = "en"
    case arabic     = "ar"
    case chinese    = "zh"
    case french     = "fr"
    case german     = "de"
    case hindi      = "hi"
    case italian    = "it"
    case portuguese = "pt"
    case russian    = "ru"
    case spanish    = "es"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english:    return "English"
        case .arabic:     return "Arabic"
        case .chinese:    return "Chinese"
        case .french:     return "French"
        case .german:     return "German"
        case .hindi:      return "Hindi"
        case .italian:    return "Italian"
        case .portuguese: return "Portuguese"
        case .russian:    return "Russian"
        case .spanish:    return "Spanish"
        }
    }

    var flag: String {
        switch self {
        case .english:    return "🇺🇸"
        case .arabic:     return "🇸🇦"
        case .chinese:    return "🇨🇳"
        case .french:     return "🇫🇷"
        case .german:     return "🇩🇪"
        case .hindi:      return "🇮🇳"
        case .italian:    return "🇮🇹"
        case .portuguese: return "🇧🇷"
        case .russian:    return "🇷🇺"
        case .spanish:    return "🇪🇸"
        }
    }
}
