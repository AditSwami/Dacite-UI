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

    init(items: [InboxItem], plannedDueDates: [Date]) {
        self.pending = items
        self.plannedDueDates = plannedDueDates
    }

    // MARK: - What's shown

    var visible: [InboxItem] { Array(pending.prefix(Self.capacity)) }
    var queuedCount: Int { max(0, pending.count - Self.capacity) }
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

    /// Sample only: once a TaskStore exists, accepting creates tasks on the server.
    func accept(_ ids: Set<InboxItem.ID>) {
        pending.removeAll { ids.contains($0.id) }
    }

    func dismiss(_ ids: Set<InboxItem.ID>) {
        pending.removeAll { ids.contains($0.id) }
    }
}
