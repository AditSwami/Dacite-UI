//
//  HomeSampleData.swift
//  Dacite-UI
//
//  Placeholder content for the Today screen until GoalStore and TaskStore exist.
//

import Foundation

struct SampleGoal: Identifiable {
    let id = UUID()
    let title: String
    let done: Int
    let total: Int
    let due: String
    let pace: String
    let onPace: Bool

    var progress: Double { Double(done) / Double(total) }
}

struct SampleFocusTask: Identifiable {
    let id = UUID()
    let title: String
    let goal: String
    let due: String
    var overdue = false
}

enum HomeSampleData {
    static let goals: [SampleGoal] = [
        .init(title: "Ship Dacite v1", done: 5, total: 8, due: "Due Mar 1", pace: "On pace for Feb 20", onPace: true),
        .init(title: "Yoopa on TestFlight", done: 3, total: 7, due: "Due Jan 25", pace: "On pace for Jan 22", onPace: true),
        .init(title: "Find a B2B problem", done: 1, total: 6, due: "Due Mar 31", pace: "On pace for May 12", onPace: false),
    ]

    static let focus: [SampleFocusTask] = [
        .init(title: "Reply to Noah’s follow-up", goal: "B2B problem", due: "2 days overdue", overdue: true),
        .init(title: "Write 5 Mom Test questions", goal: "B2B problem", due: "Today"),
        .init(title: "Write auth middleware", goal: "Dacite v1", due: "Today"),
        .init(title: "Build pact invite screen", goal: "Yoopa", due: "Today"),
    ]

    static let inboxCount = 4

    /// 23 weeks × 7 days of activity levels 0–4, generated the same way every launch.
    static let contributions: [[Int]] = (0..<23).map { week in
        (0..<7).map { day in
            let seed = (week * 7 + day) * 9301 + 49297
            let r = Double(seed % 233280) / 233280
            let ramp = 0.35 + 0.65 * Double(week) / 23
            if r > ramp + 0.3 { return 0 }
            var level = r < 0.32 ? 0 : r < 0.58 ? 1 : r < 0.78 ? 2 : r < 0.92 ? 3 : 4
            if (day == 0 || day == 6) && level > 1 { level -= 1 }
            return level
        }
    }
}
