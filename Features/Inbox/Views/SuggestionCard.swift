//
//  SuggestionCard.swift
//  Dacite-UI
//
//  One suggestion as a large card: title, description, goal and due date. Scrolls only when large text
//  doesn't fit.
//

import SwiftUI

struct SuggestionCard: View {
    let item: InboxItem
    /// Nil while the goal isn't loaded.
    let goalName: String?
    private static let cornerRadius: CGFloat = 26
    /// A tile is one line; past this size the due date would be cut off.
    private static let largestTileText = DynamicTypeSize.accessibility2

    var body: some View {
        ViewThatFits(in: .vertical) {
            content
            ScrollView { content }
                .padding(.bottom, 20)   // keeps text out of the strip a card behind shows
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Theme.surface, in: .rect(cornerRadius: Self.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: Self.cornerRadius).strokeBorder(Theme.line))
        .clipShape(.rect(cornerRadius: Self.cornerRadius))
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { tiles }
                VStack(alignment: .leading, spacing: 8) { tiles }
            }
            .dynamicTypeSize(...Self.largestTileText)
            Text(item.title)
                .font(.title.bold())
                .foregroundStyle(Theme.textPrimary)
            if !item.description.isEmpty {
                Text(item.description)
                    .font(.body)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
    }

    @ViewBuilder private var tiles: some View {
        if let goalName {
            InfoTile(systemImage: "target", text: goalName, tint: Theme.accentText)
        }
        InfoTile(systemImage: "calendar", text: DueDateText.string(for: item.deadline))
    }
}
