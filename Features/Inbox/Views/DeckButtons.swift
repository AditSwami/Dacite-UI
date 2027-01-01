//
//  DeckButtons.swift
//  Dacite-UI
//
//  Dismiss, Later and Accept as round buttons: the same three things the swipes do.
//

import SwiftUI

struct DeckButtons: View {
    let onChoose: (SwipeChoice) -> Void

    var body: some View {
        HStack(spacing: 32) {
            button("Dismiss", "xmark", tint: Theme.bad, icon: Theme.onBad, choice: .dismiss)
            button("Later", "arrow.up", tint: Theme.raised, icon: Theme.textPrimary, choice: .later)
            button("Accept", "checkmark", tint: Theme.accent, icon: Theme.onAccent, choice: .accept)
        }
    }

    private func button(_ title: String, _ systemImage: String, tint: Color, icon: Color,
                        choice: SwipeChoice) -> some View {
        Button { onChoose(choice) } label: {
            Image(systemName: systemImage)
                .font(.title2.weight(.bold))
                .foregroundStyle(icon)
                .padding(8)
        }
        .buttonStyle(.glassProminent)
        .buttonBorderShape(.circle)
        .controlSize(.large)
        .tint(tint)
        .accessibilityLabel(title)
    }
}
