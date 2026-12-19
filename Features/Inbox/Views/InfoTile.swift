//
//  InfoTile.swift
//  Dacite-UI
//
//  A small rounded tile with an icon and one short fact (a due date, a goal) shown inside a row.
//

import SwiftUI

struct InfoTile: View {
    let systemImage: String
    let text: String
    var tint: Color = Theme.textSecondary

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
            Text(text)
                .lineLimit(1)
        }
        .font(.footnote)
        .foregroundStyle(tint)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Theme.raised, in: .rect(cornerRadius: 8))
        .fixedSize()
    }
}
