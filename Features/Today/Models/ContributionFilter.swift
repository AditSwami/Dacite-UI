//
//  ContributionFilter.swift
//  Dacite-UI
//

import Foundation

/// Which contributions the heat map shows: everything, or one goal's.
enum ContributionFilter: Hashable {
    case all
    case goal(UUID)
}
