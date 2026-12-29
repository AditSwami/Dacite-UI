//
//  NeedsWorkLabel.swift
//  Dacite-UI
//
//  Marks a goal that needs more work, with an icon so it reads without color.
//

import SwiftUI

struct NeedsWorkLabel: View {
    var body: some View {
        Label("Needs work", systemImage: "exclamationmark.circle.fill")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.badText)
    }
}
