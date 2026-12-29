//
//  ContributionDay+Samples.swift
//  Dacite-UI
//
//  Random made-up days, only ever shown behind frosted glass when the real ones couldn't be fetched.
//

import Foundation

extension ContributionDay {
    /// Picked once per launch, so the squares don't reshuffle every time the view redraws.
    /// The dates are long past, so no square is marked as today or faded as future.
    static let samples = (0..<ContributionStore.weeksShown * 7).map { day in
        ContributionDay(date: Date(timeIntervalSince1970: Double(day) * 86_400), count: Int.random(in: 0...5))
    }
}
