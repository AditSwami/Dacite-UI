//
//  FrostedPlaceholder.swift
//  Dacite-UI
//
//  What a section shows when it has nothing real to show: sample content behind frosted glass,
//  with a message on top and an optional see-through button ("Add goal").
//

import SwiftUI

struct FrostedPlaceholder<Sample: View>: View {
    let message: String
    /// Optional second line, e.g. why something couldn't load.
    var detail: String? = nil
    /// No title, no button.
    var buttonTitle: String? = nil
    var action: () -> Void = {}
    /// Only there to be seen through the glass: it can't be tapped and VoiceOver skips it.
    @ViewBuilder let sample: Sample

    var body: some View {
        sample
            // The system materials blur so much that the sample disappears, so this frost is lighter.
            .blur(radius: 3)
            .opacity(0.30)
            .disabled(true)
            .accessibilityHidden(true)
            .frame(maxWidth: .infinity)
            .overlay { Theme.textPrimary.opacity(0.01) }
            .overlay { label }
            .clipShape(.rect(cornerRadius: 12))
    }

    private var label: some View {
        VStack(spacing: 4) {
            Text(message)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
            if let detail {
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
            }
            if let buttonTitle {
                Button(buttonTitle, action: action)
                    .buttonStyle(.borderless)   // no fill, and only the button itself is tappable in a list row
                    .font(.headline)
                    .tint(Theme.accentText)
                    .frame(minHeight: 40)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 16)
    }
}
