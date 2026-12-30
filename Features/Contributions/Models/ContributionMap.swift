//
//  ContributionMap.swift
//  Dacite-UI
//
//  The reply from GET /logs/heatmap and GET /logs/goalmap: every day in a range, with its count.
//

import Foundation

/// Matches the backend's `PublicHeatMap` and `PublicGoalMap`. The same shape serves both maps:
/// all goals (`gid` is nil) or one goal (`gid` is that goal), so one heat map draws either.
struct ContributionMap: Decodable, Hashable {
    let startDate: Date
    let endDate: Date
    /// One entry per day from `startDate` to `endDate`, oldest first; days with nothing done have 0.
    let heatmap: [ContributionDay]
    let gid: Int?
    /// Every task ever completed; only the heat map of all goals sends it.
    let total: Int?
}
