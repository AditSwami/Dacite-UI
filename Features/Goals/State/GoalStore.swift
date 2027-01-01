//
//  GoalStore.swift
//  Dacite-UI
//
//  The user's goals as the backend sent them, their completed counts, and what's worked out
//  from them: pace and the short name used on chips.
//

import Foundation
import Observation

@Observable @MainActor
final class GoalStore {
    /// How many goals can be active at once.
    static let capacity = 3

    private(set) var goals: [Goal] = []
    /// True once the goals have been fetched, so an empty list isn't counted as none too early.
    private(set) var hasLoaded = false

    private(set) var errorMessage: String?
    private(set) var isSaving = false
    /// Ready-to-show text for the Add Goal and Edit Goal screens.
    private(set) var saveError: String?
    /// Ready to show when the last goal couldn't be deleted.
    private(set) var deleteError: String?
    /// Goals whose deletion the server hasn't answered yet.
    private var deleting: Set<Goal.ID> = []
    private let repo: GoalRepository

    init(repo: GoalRepository) {
        self.repo = repo
    }

    // MARK: - Loading

    func getAll() async {
        do {
            goals = try await repo.getAll()
            hasLoaded = true
            errorMessage = nil
        } catch let error as APIError where error.isCancelled {
            // The user left the screen before the answer came: keep what's there.
        } catch {
            errorMessage = ErrorMessages.text(for: error, in: .general)
        }
    }

    // MARK: - Sign out

    /// Forgets everything, so the next user starts empty.
    func reset() {
        goals = []
        hasLoaded = false
        errorMessage = nil
        isSaving = false
        saveError = nil
        deleteError = nil
        deleting = []
    }

    // MARK: - Adding

    /// The goal a new task goes to until one is picked: the first active one, else the first.
    var defaultGoal: Goal? { goals.first { $0.status == .active } ?? goals.first }

    /// Every active goal slot is taken. Queued and closed goals don't count.
    var isFull: Bool { goals.count { $0.status == .active } >= Self.capacity }

    /// Nil until the goals have loaded.
    var activeCount: Int? { hasLoaded ? goals.count { $0.status == .active } : nil }

    /// Closed goals; nil until the goals have loaded.
    var completedCount: Int? { hasLoaded ? goals.count { $0.status == .closed } : nil }

    func canSave(_ form: GoalForm) -> Bool { canQueue(form) && !isFull }

    func canQueue(_ form: GoalForm) -> Bool { form.isValid && !isSaving }

    func canReplace(with form: GoalForm) -> Bool { canQueue(form) && !goals.isEmpty }

    /// Save sends the goal as active, Add to Queue as queued. True if the server saved it.
    func create(_ form: GoalForm, as status: GoalStatus) async -> Bool {
        // Queuing doesn't need a free slot; only an active goal does.
        guard status == .active ? canSave(form) : canQueue(form) else { return false }
        isSaving = true   // greys the buttons, so a double tap can't make two goals
        defer { isSaving = false }
        saveError = nil
        do {
            let goal = try await repo.create(title: form.title, description: form.description, deadline: form.deadline.endOfDay(), status: status)
            if goal.status == .active {
                goals.append(goal)
            } else if goal.status == .queued {}
                
            errorMessage = nil
            return true
        } catch {
            saveError = ErrorMessages.text(for: error, in: .general)
            return false
        }
    }

    /// True if the new goal took an active goal's place.
    func replaceGoal(with form: GoalForm) async -> Bool {
        // TODO(Adit): decide which active goal gives up its place (the user probably picks it) and
        // whether it goes to the queue or is closed, then save the new goal as active.
        false
    }

    func clearSaveError() { saveError = nil }

    // MARK: - Editing

    /// Editing doesn't take a goal slot, so a full list of active goals doesn't matter.
    func canUpdate(with form: GoalForm) -> Bool { form.isValid && !isSaving }

    /// The goal as it is now, for a screen opened with an older copy.
    func latest(_ goal: Goal) -> Goal { goals.first { $0.id == goal.id } ?? goal }

    /// Sends the title, description and due date; the status stays as it is. True if the server saved them.
    func update(_ goal: Goal, with form: GoalForm) async -> Bool {
        guard canUpdate(with: form) else { return false }
        isSaving = true
        defer { isSaving = false }
        saveError = nil
        do {
            // An empty description is sent as is: the backend reads nil as "leave unchanged", so "" clears it.
            let saved = try await repo.update(id: goal.id, title: form.title, description: form.description,
                                              deadline: form.deadline.endOfDay())
            if let index = goals.firstIndex(where: { $0.id == saved.id }) { goals[index] = saved }
            return true
        } catch {
            saveError = ErrorMessages.text(for: error, in: .general)
            return false
        }
    }

    // MARK: - Deleting

    /// Removes the goal once the server has deleted it. False if it didn't, or is already being asked to.
    func delete(_ goal: Goal) async -> Bool {
        guard deleting.insert(goal.id).inserted else { return false }
        defer { deleting.remove(goal.id) }
        deleteError = nil
        do {
            try await repo.delete(id: goal.id)
            goals.removeAll { $0.id == goal.id }
            return true
        } catch {
            deleteError = ErrorMessages.text(for: error, in: .general)
            return false
        }
    }

    /// The id if that goal is still there, so a remembered pick doesn't outlive its goal.
    func existing(_ id: Goal.ID?) -> Goal.ID? { goals.contains { $0.id == id } ? id : nil }

    // MARK: - Queue

    var hasQueued: Bool { goals.contains { $0.status == .queued } }

    /// Queued goals whose title or description contains the search text, in the server's order.
    func queued(matching search: String) -> [Goal] {
        let text = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return goals.filter { goal in
            goal.status == .queued && (text.isEmpty
                || goal.title.localizedStandardContains(text)
                || goal.description.localizedStandardContains(text))
        }
    }

    // MARK: - Per goal

    /// Changes a goal's completed count as tasks are ticked and unticked. Stays nil if the server never sent one.
    func addCompleted(_ count: Int, to goalID: Goal.ID) {
        guard let index = goals.firstIndex(where: { $0.id == goalID }) else { return }
        goals[index].completedTasks = goals[index].completedTasks.map { $0 + count }
    }

    func isOnPace(_ goal: Goal) -> Bool {
        // TODO(Adit): true when the goal finishes by its deadline at its current pace
        // (the old model compared a projected finish date with the due date). Placeholder: always on pace.
        true
    }

    /// One or two words for chips ("Dacite", "Yoopa").
    func shortName(_ goal: Goal) -> String {
        // TODO(Adit): decide how a short name is made (the backend has no field for it). Placeholder: the title.
        goal.title
    }

    /// The short name of the goal with this id; nil if it isn't loaded.
    func shortName(for id: Goal.ID) -> String? { goals.first { $0.id == id }.map(shortName) }
}
