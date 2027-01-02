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
    private static let replacementTitleLength = 5...50

    private(set) var goals: [Goal] = []
    /// True once the goals have been fetched, so an empty list isn't counted as none too early.
    private(set) var hasLoaded = false

    private(set) var errorMessage: String?
    private(set) var isSaving = false
    /// Ready-to-show text for the Add Goal and Edit Goal screens.
    private(set) var saveError: String?
    /// Ready to show above Today's goals when finishing or deleting fails.
    private(set) var actionError: String?
    /// Ready to show on the Queue page when starting a goal fails.
    private(set) var startError: String?
    private var pendingRemoval: Set<Goal.ID> = []
    /// Goals the server hasn't made active yet. Each already takes a place.
    private var pendingStarts: Set<Goal.ID> = []
    private var goalsVersion = 0
    private var replacement: UUID?
    private let repo: GoalRepository

    init(repo: GoalRepository) {
        self.repo = repo
    }

    // MARK: - Loading

    func getAll() async {
        guard replacement == nil else { return }
        let version = goalsVersion
        do {
            let loaded = try await repo.getAll()
            guard version == goalsVersion else { return }
            goals = loaded
            hasLoaded = true
            errorMessage = nil
        } catch let error as APIError where error.isCancelled {
            // The user left the screen before the answer came: keep what's there.
        } catch {
            guard version == goalsVersion else { return }
            errorMessage = ErrorMessages.text(for: error, in: .general)
        }
    }

    // MARK: - Sign out

    /// Forgets everything, so the next user starts empty.
    func reset() {
        goalsVersion += 1
        goals = []
        hasLoaded = false
        errorMessage = nil
        isSaving = false
        saveError = nil
        actionError = nil
        startError = nil
        pendingRemoval = []
        pendingStarts = []
        replacement = nil
    }

    // MARK: - Adding

    var activeGoals: [Goal] { goals.filter { $0.status == .active } }

    var taskDestinations: [Goal] {
        goals.filter { $0.status != .closed && !pendingRemoval.contains($0.id) }
    }

    /// The first active task destination, falling back to the queue.
    var defaultGoal: Goal? { taskDestinations.first { $0.status == .active } ?? taskDestinations.first }

    /// Every active goal slot is taken. Queued and closed goals don't count.
    var isFull: Bool { goals.count { $0.status == .active } >= Self.capacity }

    /// Nil until the goals have loaded.
    var activeCount: Int? { hasLoaded ? goals.count { $0.status == .active } : nil }

    /// Closed goals; nil until the goals have loaded.
    var completedCount: Int? { hasLoaded ? goals.count { $0.status == .closed } : nil }

    func canSave(_ form: GoalForm) -> Bool { canQueue(form) && !isFull }

    func canQueue(_ form: GoalForm) -> Bool { form.isValid && !isSaving }

    var replaceableGoals: [Goal] {
        activeGoals.filter { !pendingRemoval.contains($0.id) && !pendingStarts.contains($0.id) }
    }

    func canReplace(with form: GoalForm) -> Bool {
        canQueue(form) && isFull && !replaceableGoals.isEmpty
            && Self.replacementTitleLength.contains(form.title.unicodeScalars.count)
            && !form.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && form.deadline.endOfDay() >= .now
    }

    /// Save sends the goal as active, Add to Queue as queued. True if the server saved it.
    func create(_ form: GoalForm, as status: GoalStatus) async -> Bool {
        // Queuing doesn't need a free slot; only an active goal does.
        guard status == .active ? canSave(form) : canQueue(form) else { return false }
        isSaving = true   // greys the buttons, so a double tap can't make two goals
        defer { isSaving = false }
        saveError = nil
        do {
            let goal = try await repo.create(title: form.title, description: form.description, deadline: form.deadline.endOfDay(), status: status)
            goalsVersion += 1   // a refresh started before this reply may be missing the new goal
            if !goals.contains(where: { $0.id == goal.id }) { goals.append(goal) }
            errorMessage = nil
            return true
        } catch {
            saveError = ErrorMessages.text(for: error, in: .general)
            return false
        }
    }

    /// Queue the picked goal first to free a slot. Publish the changes together once the requests settle.
    func replaceGoal(_ goal: Goal, with form: GoalForm) async -> Bool {
        guard canReplace(with: form), replaceableGoals.contains(where: { $0.id == goal.id }) else { return false }
        let operation = UUID()
        let new = NewGoal(title: form.title, description: form.description,
                          deadline: form.deadline.endOfDay(), status: .active)
        let knownIDs = Set(goals.map(\.id))
        replacement = operation
        pendingRemoval.insert(goal.id)
        goalsVersion += 1
        isSaving = true
        saveError = nil
        defer {
            if replacement == operation {
                replacement = nil
                pendingRemoval.remove(goal.id)
                isSaving = false
            }
        }

        let queued: Goal
        do {
            queued = try await repo.update(id: goal.id, status: .queued)
        } catch {
            guard replacement == operation else { return false }
            let needsCheck = needsReplacementCheck(error)
            let loaded = needsCheck ? try? await repo.getAll() : nil
            guard replacement == operation else { return false }
            if let loaded { goals = loaded }
            saveError = replacementError(error, for: goal.id, unchecked: loaded == nil && needsCheck)
            return false
        }
        guard replacement == operation else { return false }

        do {
            let saved = try await repo.create(title: new.title, description: new.description,
                                              deadline: new.deadline, status: new.status)
            guard replacement == operation else { return false }
            applyReplacementStatus(queued)
            goals.append(saved)
            errorMessage = nil
            return true
        } catch {
            guard replacement == operation else { return false }
            let createError = error
            if needsReplacementCheck(createError) {
                let loaded = try? await repo.getAll()
                guard replacement == operation else { return false }
                guard let loaded else {
                    applyReplacementStatus(queued)
                    saveError = replacementError(createError, for: goal.id, unchecked: true)
                    return false
                }
                // A committed POST can lose its reply. An older goal with the same fields doesn't count.
                if loaded.contains(where: {
                    !knownIDs.contains($0.id) && $0.status == new.status && $0.title == new.title
                        && $0.description == new.description && $0.deadline == new.deadline
                }), loaded.contains(where: { $0.id == goal.id && $0.status == .queued }) {
                    goals = loaded
                    errorMessage = nil
                    return true
                }
            }

            do {
                let restored = try await repo.update(id: goal.id, status: .active)
                guard replacement == operation else { return false }
                applyReplacementStatus(restored)
                saveError = replacementError(createError, for: goal.id)
            } catch {
                guard replacement == operation else { return false }
                let loaded = try? await repo.getAll()
                guard replacement == operation else { return false }
                if let loaded { goals = loaded } else { applyReplacementStatus(queued) }
                saveError = replacementError(createError, for: goal.id,
                                             unchecked: loaded == nil && needsReplacementCheck(error))
            }
            return false
        }
    }

    private func applyReplacementStatus(_ saved: Goal) {
        guard let index = goals.firstIndex(where: { $0.id == saved.id }) else { return }
        goals[index].status = saved.status
        goals[index].updatedAt = saved.updatedAt
    }

    private func needsReplacementCheck(_ error: Error) -> Bool {
        guard let error = error as? APIError else { return false }
        return error.status.map { $0 >= 500 } ?? true
    }

    private func replacementError(_ error: Error, for id: Goal.ID, unchecked: Bool = false) -> String {
        ErrorMessages.replacement(error, queued: goals.contains { $0.id == id && $0.status == .queued },
                                  unchecked: unchecked)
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
        guard pendingRemoval.insert(goal.id).inserted else { return false }
        defer { pendingRemoval.remove(goal.id) }
        actionError = nil
        do {
            try await repo.delete(id: goal.id)
            goals.removeAll { $0.id == goal.id }
            return true
        } catch {
            actionError = ErrorMessages.text(for: error, in: .general)
            return false
        }
    }

    /// A remembered task destination is usable only while it can take tasks.
    func taskDestination(_ id: Goal.ID?) -> Goal.ID? { taskDestinations.contains { $0.id == id } ? id : nil }

    // MARK: - Finishing

    func showsFinishTab(for goal: Goal, counts: TaskCounts?) -> Bool {
        goal.status == .active && counts.map { $0.done > 0 && $0.open == 0 } == true
    }

    func isRemoving(_ goal: Goal) -> Bool { pendingRemoval.contains(goal.id) }

    /// Keep the goal on Today until the server closes it.
    func finish(_ goal: Goal, settledCounts: () async -> TaskCounts?) async {
        guard pendingRemoval.insert(goal.id).inserted else { return }
        defer { pendingRemoval.remove(goal.id) }
        let counts = await settledCounts()
        guard let current = goals.first(where: { $0.id == goal.id }),
              showsFinishTab(for: current, counts: counts) else { return }
        actionError = nil
        do {
            let saved = try await repo.update(id: goal.id, status: .closed)
            guard let index = goals.firstIndex(where: { $0.id == saved.id }) else { return }
            goalsVersion += 1   // a refresh started before this reply may still carry the active goal
            goals[index] = saved
        } catch {
            actionError = ErrorMessages.text(for: error, in: .general)
        }
    }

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

    /// False while this goal is being started, or when the goals being started fill the free places.
    func canStart(_ goal: Goal) -> Bool {
        !pendingStarts.contains(goal.id)
            && goals.count { $0.status == .active } + pendingStarts.count < Self.capacity
    }

    /// Makes a queued goal active. It stays in the queue until the server agrees.
    func start(_ goal: Goal) async {
        guard latest(goal).status == .queued, canStart(goal) else { return }
        pendingStarts.insert(goal.id)
        defer { pendingStarts.remove(goal.id) }
        startError = nil
        do {
            let saved = try await repo.update(id: goal.id, status: .active)
            guard let index = goals.firstIndex(where: { $0.id == saved.id }) else { return }
            goalsVersion += 1   // a refresh started before this reply may still carry the queued goal
            goals[index] = saved
        } catch {
            startError = ErrorMessages.text(for: error, in: .startGoal)
        }
    }

    func clearStartError() { startError = nil }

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
