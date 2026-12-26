//
//  FilterOption.swift
//  Dacite-UI
//
//  One choice in a row of FilterChips: what it stands for, and its label.
//

struct FilterOption<ID: Hashable>: Identifiable {
    let id: ID
    let title: String
}
