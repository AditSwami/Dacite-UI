//
//  ContributionDay.swift
//  Dacite-UI
//

import Foundation

/// One square of the contribution heat map. Built by ContributionStore, drawn by ContributionGrid.
struct ContributionDay: Identifiable, Hashable {
    let date: Date
    let count: Int
    /// 0–4, how dark the square is.
    let level: Int
    let isToday: Bool
    let isFuture: Bool

    var id: Date { date }
}
