//
//  LanguagePickerView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct LanguagePickerView: View {

    @AppStorage("selectedLanguage") private var selectedLanguageCode = AppLanguage.english.rawValue
    @Environment(\.dismiss) private var dismiss

    private var selectedLanguage: AppLanguage {
        AppLanguage(rawValue: selectedLanguageCode) ?? .english
    }

    var body: some View {
        NavigationStack {
            List(AppLanguage.allCases) { language in
                Button {
                    selectedLanguageCode = language.rawValue
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        Text(language.flag)
                            .font(.title2)

                        Text(language.displayName)
                            .foregroundStyle(.primary)

                        Spacer()

                        if selectedLanguage == language {
                            Image(systemName: "checkmark")
                                .foregroundStyle(Color.brand)
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
