//
//  NothingFinishedRow.swift
//  Dacite-UI
//
//  The row Review shows instead of an empty list of completed tasks.
//

import SwiftUI

struct NothingFinishedRow: View {
    var body: some View {
        Text("Nothing finished this week")
            .foregroundStyle(Theme.textSecondary)
    }
}
