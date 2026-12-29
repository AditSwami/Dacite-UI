//
//  CompletedTasksView.swift
//  Dacite-UI
//
//  Every task finished in one week, newest first. Opened from the Compare layout.
//

import SwiftUI

struct CompletedTasksView: View {
    let tasks: [CompletedTask]

    var body: some View {
        List {
            Section {
                if tasks.isEmpty { NothingFinishedRow() }
                ForEach(tasks) { task in
                    CompletedTaskRow(task: task)
                }
            }
            .daciteRows()
        }
        .daciteListStyle()
        .navigationTitle("Completed tasks")
        .navigationBarTitleDisplayMode(.inline)
    }
}
