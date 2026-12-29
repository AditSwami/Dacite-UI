//
//  NeedsWorkLabel.swift
//  Dacite-UI
//
//  Marks a goal that needs more work, with an icon so it reads without color.
//

import SwiftUI

struct NeedsWorkLabel: View {
    var body: some View {
        // Not a `Label`: inside a list it gets an icon column, and the row's divider starts under its text.
        HStack(spacing: 4) {
            Image(systemName: "exclamationmark.circle.fill")
                .accessibilityHidden(true)
            Text("Needs work")
        }
        .font(.footnote.weight(.semibold))
        .foregroundStyle(Theme.badText)
    }
}
