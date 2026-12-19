//
//  SectionHeader.swift
//  Dacite-UI
//
//  Bold section title whose first letter lines up with the card's left edge.
//

import SwiftUI

struct SectionHeader: View {
    let title: String

    /// List section headers start inset from the card edge by this much; pulling back by it aligns them.
    private let cardInset: CGFloat = 16

    var body: some View {
        Text(title)
            .font(.title3.bold())
            .foregroundStyle(Theme.textPrimary)
            .textCase(nil)
            .padding(.leading, -cardInset)
            .accessibilityAddTraits(.isHeader)
    }
}
