//
//  FocusTask.swift
//  Dacite-UI
//

import Foundation

/// A task picked for today's Focus list.
struct FocusTask: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let goalName: String
    let due: Date
}
