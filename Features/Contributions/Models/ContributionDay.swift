//
//  ContributionDay.swift
//  Dacite-UI
//
//  One day of contributions: how many tasks were completed that day. Matches the backend's `DateMap`.
//

import Foundation

/// A contribution is a count of completed tasks on one day, built by the server from its task logs.
/// It isn't a log: the app never receives individual logs, only these daily totals.
struct ContributionDay: Decodable, Identifiable, Hashable {
    /// Start of the day, in the device's time zone.
    let date: Date
    let count: Int

    var id: Date { date }
}
