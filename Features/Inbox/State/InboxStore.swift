//
//  InboxStore.swift
//  Dacite-UI
//
//  The inbox holds at most `capacity` suggestions. Anything past that waits in a queue
//  (never deleted) and moves up as the user accepts or dismisses items. Newest first, as the server sends them.
//

import Foundation
import Observation

@Observable @MainActor
final class InboxStore {
    /// Most suggestions shown at once. When the inbox is full, Today shows a shortcut to it.
    static let capacity = 10

    /// Everything waiting for review, as the server sent it. The first `capacity` are visible.
    private var pending: [InboxItem] = []
    private(set) var isSaving = false
    private let calendar = Calendar.current
    private let repo: InboxRepository

    init(repo: InboxRepository) {
        self.repo = repo
    }

    // MARK: - Loading

    func load() async {
        do {
            pending = try await repo.getAll()
        } catch {
            // TODO(Adit): expose a ready-to-show message with ErrorMessages.text(for:in:), sign out on a 401, and
            // ignore cancellations. Until then a failed fetch keeps what was there ("Inbox Zero" if nothing was).
        }
    }

    // MARK: - Sign out

    /// Forgets everything, so the next user starts empty.
    func reset() {
        pending = []
        isSaving = false
        searchText = ""
        goalFilter = nil
    }

    // MARK: - Deleted goals

    /// Drops a deleted goal's suggestions; the server has already deleted them.
    func forgetSuggestions(of goalID: Goal.ID) {
        pending.removeAll { $0.gid == goalID }
        if goalFilter == goalID { goalFilter = nil }
    }

    // MARK: - Search and filter

    /// What the user typed in the search bar.
    var searchText = ""
    /// The goal tab picked; nil means All.
    var goalFilter: Goal.ID?

    /// The visible suggestions after search and goal filter.
    var shown: [InboxItem] {
        // TODO(Adit): keep items whose gid matches `goalFilter` (nil = all) and whose title or
        // description contains `searchText` (ignore case; empty = all). Returns everything until then.
        visible
    }

    // MARK: - What's shown

    var visible: [InboxItem] { Array(pending.prefix(Self.capacity)) }
    var isFull: Bool { pending.count >= Self.capacity }
    var isEmpty: Bool { pending.isEmpty }

    /// Other visible suggestions due the same day. SessionCoordinator adds the goals' tasks.
    func clashCount(for item: InboxItem) -> Int { suggestions(dueOn: item.deadline, besides: item).count }

    /// The visible suggestions due on `day`, without `item` itself.
    func suggestions(dueOn day: Date, besides item: InboxItem) -> [InboxItem] {
        visible.filter { $0.id != item.id && calendar.isDate($0.deadline, inSameDayAs: day) }
    }

    // MARK: - Actions

    /// Adds suggestions to the end; they wait in the queue if the inbox is full.
    func receive(_ items: [InboxItem]) {
        pending.append(contentsOf: items)
    }

    func getMessage(_ id: Int) async -> InboxItem? {
        do {
            return try await repo.getMessage(String(id))
        } catch {
            return nil
        }
    }
    
    func addMessage(message: InboxCreate) async {
        do {
            let res = try await repo.createMessage(message: message)
            pending.append(res)
            
        } catch {
            
        }
    }
    
    /// Accepts the suggestions, one after another. Each leaves the inbox once the server has made it a task.
    /// Returns the new tasks.
    func accept(_ ids: Set<InboxItem.ID>) async -> [GoalTask] {
        var accepted: [GoalTask] = []
        for item in pending where ids.contains(item.id) {
            if let task = await accept(item) { accepted.append(task) }
        }
        return accepted
    }

    /// Accepts one suggestion from its page, with whatever was changed there. Returns the new task, or nil if it failed.
    func accept(_ item: InboxItem, with form: TaskForm) async -> GoalTask? {
        guard form.isValid else { return nil }
        var edited = item
        edited.title = form.title
        edited.description = form.description
        edited.deadline = form.deadline
        return await accept(edited)
    }

    private func accept(_ item: InboxItem) async -> GoalTask? {
        // The server refuses a time that has passed, and a suggestion due today counts until the day ends.
        var sent = item
        sent.deadline = item.deadline.endOfDay()
        do {
            let task = try await repo.accept(sent)
            pending.removeAll { $0.id == item.id }
            return task
        } catch {
            // TODO(Adit): expose a ready-to-show message with ErrorMessages.text(for:in:) and sign out on a 401.
            // Until then a suggestion that couldn't be accepted just stays in the inbox.
            return nil
        }
    }

    /// True if what's typed differs from the suggestion as the server last sent it, and can be sent.
    func canUpdate(_ item: InboxItem, with form: TaskForm) -> Bool {
        let saved = pending.first { $0.id == item.id } ?? item
        let hasChanges = form.title != saved.title || form.description != saved.description
            || !calendar.isDate(form.deadline, inSameDayAs: saved.deadline)
        return hasChanges && form.isValid && !isSaving
    }

    /// Sends the title, description and due date, and shows the suggestion the server answers with.
    func update(_ item: InboxItem, with form: TaskForm) async {
        isSaving = true
        defer { isSaving = false }
        do {
            let saved = try await repo.update(id: item.id, title: form.title, description: form.description,
                                              deadline: form.deadline.endOfDay())
            if let index = pending.firstIndex(where: { $0.id == saved.id }) { pending[index] = saved }
        } catch {
            // TODO(Adit): expose a ready-to-show message with ErrorMessages.text(for:in:) and sign out on a 401.
            // Until then Save Changes just stays available when the changes couldn't be saved.
        }
    }

    /// Tells the server the suggestion was read just now, and shows it as read once the server confirms.
    /// Does nothing if it was already read.
    func markRead(_ item: InboxItem) async {
        guard pending.contains(where: { $0.id == item.id && $0.isUnread }) else { return }
        do {
            let saved = try await repo.update(id: item.id, read: .now)
            if let index = pending.firstIndex(where: { $0.id == saved.id }) { pending[index] = saved }
        } catch {
            // TODO(Adit): sign out on a 401. Otherwise it stays unread, and opening it again tries again.
        }
    }

    /// Tells the server to forget the suggestion was read, and shows it as unread once the server confirms.
    func markUnread(_ item: InboxItem) async {
        do {
            try await repo.markUnread(id: item.id)
            if let index = pending.firstIndex(where: { $0.id == item.id }) { pending[index].read = nil }
        } catch {
            // TODO(Adit): expose a ready-to-show message with ErrorMessages.text(for:in:) and sign out on a 401.
            // Until then a suggestion that couldn't be changed just stays read.
        }
    }

    /// Deletes one suggestion. True once it has left the inbox.
    func dismiss(_ item: InboxItem) async -> Bool {
        await dismiss([item.id])
        return !pending.contains { $0.id == item.id }
    }

    /// Deletes the suggestions on the server, one after another. Each leaves the list once the server confirms.
    func dismiss(_ ids: Set<InboxItem.ID>) async {
        for id in ids {
            do {
                try await repo.delete(id: id)
                pending.removeAll { $0.id == id }
            } catch {
                // TODO(Adit): expose a ready-to-show message with ErrorMessages.text(for:in:) and sign out on a 401.
                // Until then a suggestion that couldn't be deleted just stays in the list.
            }
        }
    }
}
