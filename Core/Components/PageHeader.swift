//
//  PageHeader.swift
//  Dacite-UI
//
//  The top of a goal's or task's page: its title, when it's due and its description (left out when empty).
//  In the page, not the navigation bar: the bar cuts long titles off after one line.
//

import SwiftUI

struct PageHeader: View {
    let title: String
    let deadline: Date
    var description: String? = nil
    var isOverdue = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.largeTitle.bold())
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(DueDateText.string(for: deadline))
                .font(.headline)
                .foregroundStyle(isOverdue ? Theme.badText : Theme.textSecondary)
            if let description, !description.isEmpty {
                Text(description)
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.top, 8)
            }
        }
    }
}
