//
//  MessageLabel.swift
//  Dacite-UI
//
//  One line of feedback under a form: an error (red, with an icon) or a hint (grey).
//

import SwiftUI

struct MessageLabel: View {
    enum Kind { case error, hint }

    let text: String
    var kind: Kind = .error

    var body: some View {
        switch kind {
        case .error:
            Label(text, systemImage: "exclamationmark.circle")
                .foregroundStyle(Theme.badText)
        case .hint:
            Text(text)
                .foregroundStyle(Theme.textSecondary)
        }
    }
}
