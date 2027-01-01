//
//  UpNextCard.swift
//  Dacite-UI
//
//  The suggestion to decide on now, large, at the top of the Inbox, with Later and Accept. The row it sits
//  in supplies the swipes.
//

import SwiftUI

struct UpNextCard: View {
    let item: InboxItem
    /// Nil while the goal isn't loaded.
    let goalName: String?
    let onLater: () -> Void
    let onAccept: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private static let cornerRadius: CGFloat = 26
    private static let descriptionLines = 3
    /// A tile is one line; past this size the due date would be cut off.
    private static let largestTileText = DynamicTypeSize.accessibility2

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Up next")
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(Theme.accentText)
            Text(item.title)
                .font(.title2.bold())
                .foregroundStyle(Theme.textPrimary)
            if !item.description.isEmpty {
                Text(item.description)
                    .font(.body)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(Self.descriptionLines)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { tiles }
                VStack(alignment: .leading, spacing: 8) { tiles }
            }
            .dynamicTypeSize(...Self.largestTileText)
            // Side by side would break the words at the largest sizes.
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading))
                : AnyLayout(HStackLayout())
            layout {
                later
                if !typeSize.isAccessibilitySize { Spacer() }
                accept
            }
            .padding(.top, 4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Self.cornerRadius))
    }

    @ViewBuilder private var tiles: some View {
        if let goalName {
            InfoTile(systemImage: "target", text: goalName, tint: Theme.accentText)
        }
        InfoTile(systemImage: "calendar", text: DueDateText.string(for: item.deadline))
    }

    // Styled buttons, so a tap on one doesn't also open the row they're in.
    private var later: some View {
        Button("Later", systemImage: "arrow.uturn.forward", action: onLater)
            .buttonStyle(.bordered)
            .tint(Theme.textSecondary)
    }

    private var accept: some View {
        Button("Accept", systemImage: "checkmark", action: onAccept)
            .buttonStyle(.borderedProminent)
            .foregroundStyle(Theme.onAccent)
    }
}
