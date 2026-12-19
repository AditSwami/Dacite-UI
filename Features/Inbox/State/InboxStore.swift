//
//  InboxStore.swift
//  Dacite-UI
//
//  The inbox holds at most `capacity` suggestions. Anything past that waits in a queue
//  (never deleted) and moves up, oldest first, as the user accepts or dismisses items.
//

import Foundation
import Observation

@Observable @MainActor
final class InboxStore {
    /// Most suggestions shown at once. When the inbox is full, Today shows a shortcut to it.
    static let capacity = 10

    /// Everything waiting for review, oldest first. The first `capacity` are visible.
    private var pending: [InboxItem]
    /// Due dates of tasks already planned, used to spot clashes.
    private let plannedDueDates: [Date]
    private let calendar = Calendar.current

    /// Goal short names offered as filter tabs, in the order given.
    let goalNames: [String]

    init(items: [InboxItem], plannedDueDates: [Date], goalNames: [String]) {
        self.pending = items
        self.plannedDueDates = plannedDueDates
        self.goalNames = goalNames
    }

    // MARK: - Search and filter

    /// What the user typed in the search bar.
    var searchText = ""
    /// The goal tab picked; nil means All.
    var goalFilter: String?

    /// The visible suggestions after search and goal filter.
    var shown: [InboxItem] {
        // TODO(Adit): keep items whose goalName matches `goalFilter` (nil = all) and whose title or
        // detail contains `searchText` (ignore case; empty = all). Returns everything until then.
        visible
    }

    // MARK: - What's shown

    var visible: [InboxItem] { Array(pending.prefix(Self.capacity)) }
    var isFull: Bool { pending.count >= Self.capacity }
    var isEmpty: Bool { pending.isEmpty }

    /// Other tasks due the same day: planned tasks plus other visible suggestions.
    func clashCount(for item: InboxItem) -> Int {
        let planned = plannedDueDates.filter { calendar.isDate($0, inSameDayAs: item.due) }.count
        let others = visible.filter { $0.id != item.id && calendar.isDate($0.due, inSameDayAs: item.due) }.count
        return planned + others
    }

    // MARK: - Actions

    /// Adds suggestions to the end; they wait in the queue if the inbox is full.
    func receive(_ items: [InboxItem]) {
        pending.append(contentsOf: items)
    }

    /// Local only: once a TaskStore exists, accepting creates tasks on the server.
    func accept(_ ids: Set<InboxItem.ID>) {
        pending.removeAll { ids.contains($0.id) }
    }

    func dismiss(_ ids: Set<InboxItem.ID>) {
        pending.removeAll { ids.contains($0.id) }
    }
}
