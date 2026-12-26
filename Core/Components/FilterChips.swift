//
//  FilterChips.swift
//  Dacite-UI
//
//  A scrolling row of small native glass buttons; one is selected at a time.
//  Generic, so any feature can filter by anything: pass the options and a binding.
//

import SwiftUI

struct FilterChips<ID: Hashable>: View {
    let options: [FilterOption<ID>]
    @Binding var selection: ID

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 6) {
                ForEach(options) { option in
                    chip(option)
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .buttonBorderShape(.capsule)
        .controlSize(.small)
        .sensoryFeedback(.selection, trigger: selection)
    }

    /// The selected chip is prominent glass tinted with the accent; the rest are plain glass.
    @ViewBuilder private func chip(_ option: FilterOption<ID>) -> some View {
        if option.id == selection {
            Button(option.title) {}
                .buttonStyle(.glassProminent)
                .tint(Theme.accent)
                .foregroundStyle(Theme.onAccent)
                .accessibilityAddTraits(.isSelected)
        } else {
            Button(option.title) { selection = option.id }
                .buttonStyle(.glass)
                .foregroundStyle(Theme.textPrimary)
        }
    }
}
