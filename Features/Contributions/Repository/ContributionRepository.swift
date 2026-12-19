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

    private func range(_ start: Date, _ end: Date) -> [URLQueryItem] {
        [URLQueryItem(name: "start_date", value: start.ISO8601Format()),
         URLQueryItem(name: "end_date", value: end.ISO8601Format())]
    }
}
