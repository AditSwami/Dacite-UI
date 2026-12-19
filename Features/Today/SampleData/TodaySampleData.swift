//
//  TodaySampleData.swift
//  Dacite-UI
//
//  Placeholder content for the Today screen until the goals and tasks endpoints are wired up.
//  Generated the same way every launch, so the screen doesn't jump around.
//

import Foundation

enum TodaySampleData {
    static let goals: [GoalSummary] = [
        goal("Ship Dacite v1", short: "Dacite", done: 5, of: 8, due: 73, projected: 64, effort: 1.0, idleDays: 0),
        goal("Yoopa on TestFlight", short: "Yoopa", done: 3, of: 7, due: 38, projected: 35, effort: 0.6, idleDays: 1),
        goal("Find a B2B problem", short: "B2B", done: 1, of: 6, due: 103, projected: 145, effort: 0.55, idleDays: 5),
    ]

    static let focus: [FocusTask] = [
        .init(title: "Reply to Noah’s follow-up", goalName: "B2B problem", due: day(-2)),
        .init(title: "Write 5 Mom Test questions", goalName: "B2B problem", due: day(0)),
        .init(title: "Write auth middleware", goalName: "Dacite v1", due: day(0)),
        .init(title: "Build pact invite screen", goalName: "Yoopa", due: day(0)),
    ]

    // MARK: - Generators

    private static func day(_ offset: Int) -> Date { .daysFromToday(offset) }

    private static func goal(_ title: String, short: String, done: Int, of total: Int, due: Int, projected: Int,
                             effort: Double, idleDays: Int) -> GoalSummary {
        GoalSummary(id: UUID(), title: title, shortName: short, done: done, total: total,
                    due: day(due), projectedFinish: day(projected),
                    activity: activity(seed: title.count, effort: effort, idleDays: idleDays))
    }

    /// ~21 weeks of daily task counts. `effort` scales how busy the goal is;
    /// the last `idleDays` days are empty, so least-worked ordering has something to show.
    private static func activity(seed: Int, effort: Double, idleDays: Int) -> [Date: Int] {
        var result: [Date: Int] = [:]
        for offset in 0..<150 where offset >= idleDays {
            let r = Double(((offset + 7) * 9301 + seed * 49297) % 233280) / 233280
            let count = r < 1 - effort * 0.8 ? 0 : Int(r * 4 * effort) + 1
            if count > 0 { result[day(-offset)] = count }
        }
        return result
    }
}
