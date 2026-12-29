//
//  WeekTotal.swift
//  Dacite-UI
//
//  How many tasks were finished in one week: one bar of the Profile tab's trend graph.
//

import Foundation

struct WeekTotal: Identifiable, Hashable {
    /// The week's Sunday.
    let start: Date
    let count: Int

    var id: Date { start }
}
