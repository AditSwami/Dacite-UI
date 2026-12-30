//
//  ContributionRepository.swift
//  Dacite-UI
//
//  The contribution endpoints (the backend's /logs routes). No state and no decisions.
//

import Foundation

struct ContributionRepository {
    let client: APIClient

    /// GET /logs/heatmap: tasks completed per day across every goal, from `start` to `end`.
    func all(from start: Date, to end: Date) async throws -> ContributionMap {
        try await client.send("logs/heatmap", query: range(start, end))
    }

    /// GET /logs/goalmap: tasks completed per day for one goal, from `start` to `end`.
    func goal(_ goalID: Int, from start: Date, to end: Date) async throws -> ContributionMap {
        try await client.send("logs/goalmap", query: range(start, end) + [URLQueryItem(name: "gid", value: String(goalID))])
    }

    /// GET /logs/review: the tasks finished from `start` up to `end`, by goal, with the counts from
    /// `previousStart` up to `start`. Both ends are instants, and the last one isn't included.
    func review(from start: Date, to end: Date, comparedFrom previousStart: Date) async throws -> ReviewLog {
        try await client.send("logs/review", query: [
            URLQueryItem(name: "previous_start", value: previousStart.ISO8601Format()),
            URLQueryItem(name: "start", value: start.ISO8601Format()),
            URLQueryItem(name: "end", value: end.ISO8601Format())
        ])
    }

    /// The range, plus the phone's time zone so the server counts each task on the day it was here.
    private func range(_ start: Date, _ end: Date) -> [URLQueryItem] {
        [URLQueryItem(name: "start_date", value: start.ISO8601Format()),
         URLQueryItem(name: "end_date", value: end.ISO8601Format()),
         URLQueryItem(name: "timezone", value: TimeZone.current.identifier)]
    }
}
