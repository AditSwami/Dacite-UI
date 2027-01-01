//
//  SessionCoordinator.swift
//  Dacite-UI
//
//  Runs the steps that span several features: sign in or up, then load the user's goals,
//  tasks, contributions, inbox and profile photo together; load them again on a refresh; sign out and clear them all;
//  complete or undo a task and update the contributions and its goal's count; put each goal's done/total together;
//  pick the finished goal Today offers to close; start a queued goal; delete a goal along with its tasks and suggestions;
//  accept suggestions as tasks; count what clashes with a suggestion. Each store still only changes its own state; this class only calls their methods.
//

import Foundation
import Observation

@Observable @MainActor
final class SessionCoordinator {
    private let users: UserStore
    private let goals: GoalStore
    private let tasks: TaskStore
    private let contributions: ContributionStore
    private let inbox: InboxStore
    private let preferences: UserPreferencesStore

    init(users: UserStore, goals: GoalStore, tasks: TaskStore, contributions: ContributionStore,
         inbox: InboxStore, preferences: UserPreferencesStore) {
        self.users = users
        self.goals = goals
        self.tasks = tasks
        self.contributions = contributions
        self.inbox = inbox
        self.preferences = preferences
        // Weak: `users` is held here, so a strong capture would keep both alive for good.
        users.onSignOut = { [weak self] in
            self?.clearAll()
            self?.preferences.turnOffReminder()   // not in `clearAll()`, which signing in runs too
        }
    }

    // MARK: - Sign in / sign up
    
    func launch() async {
        await users.launchSignIn()
        guard users.user != nil else { return }
        await loadAll()
        await preferences.loadReminder()   // last: iOS can be slow to answer, and sign-in doesn't need it
    }

    /// Signs in or creates the account, then loads everything the user needs.
    func submit(_ form: AuthForm) async {
        await users.submit(form)
        guard users.user != nil else { return }   // UserStore already shows why it failed
        clearAll()   // an answer to the previous user's request may have arrived after they signed out
        await loadAll()
    }

    /// Loads contributions, goals, today's tasks, the inbox and the photo side by side, then every goal's tasks.
    func loadAll() async {
        async let days: Void = contributions.load()
        async let allGoals: Void = goals.getAll()
        async let today: Void = tasks.loadTodaysTasks()
        async let suggestions: Void = inbox.load()
        async let photo: Void = preferences.loadPhoto()
        _ = await (days, allGoals, today, suggestions, photo)
        await tasks.loadTasks(for: goals.goals)   // needs the goals first
    }

    /// Loads the inbox again, then every goal's tasks, which `clashCount(for:)` compares it with.
    func reloadInbox() async {
        await inbox.load()
        await tasks.loadTasks(for: goals.goals)
    }

    /// Loads what the Profile tab shows from the server again: goals, days and photo, then the active goals' tasks.
    func reloadProfile() async {
        async let allGoals: Void = goals.getAll()
        async let days: Void = contributions.load()
        async let photo: Void = preferences.loadPhoto()
        _ = await (allGoals, days, photo)
        await tasks.loadTasks(for: goals.activeGoals)   // needs the goals first
    }

    /// Loads tasks only for goals that have none yet: one just created, or whose fetch failed.
    /// Every goal, not only active ones, since Today shows a count for each.
    func loadMissingTasks() async {
        await tasks.loadTasks(for: goals.goals.filter { tasks.goalTasks[$0.id] == nil })
    }

    /// Loads one goal's tasks and progress line again.
    func reload(_ goal: Goal) async {
        await tasks.loadTasks(for: goal)
        await contributions.loadGoalDays(for: goal.id)
    }

    // MARK: - Goals

    /// Deletes the goal, then forgets what the server deleted with it. Contributions keep its finished tasks.
    func deleteGoal(_ goal: Goal) async {
        guard await goals.delete(goal) else { return }   // GoalStore already shows why it failed
        tasks.forgetTasks(of: goal.id)
        inbox.forgetSuggestions(of: goal.id)
    }

    /// The first finishable goal and its one-based position in the active list on Today.
    var nextGoalToFinish: (goal: Goal, position: Int)? {
        guard let first = goals.activeGoals.enumerated().first(where: {
            goals.showsFinishTab(for: $0.element, counts: taskCounts(for: $0.element))
        }) else { return nil }
        return (first.element, first.offset + 1)
    }

    /// A pending completion or deletion may still have time to undo.
    func hasPendingTaskRemoval(for goal: Goal) -> Bool {
        tasks.removed.contains { $0.task.gid == goal.id }
    }

    func finishGoal(_ goal: Goal) async {
        await goals.finish(goal) {
            await tasks.finishRemovals(for: goal.id)
            return taskCounts(for: goals.latest(goal))
        }
    }

    /// Starts a queued goal, making sure its tasks are on hand so Today can show its count.
    func startGoal(_ goal: Goal) async {
        await goals.start(goal)
        await loadMissingTasks()
    }

    // MARK: - Tasks

    /// The goal's done/total; nil until both its completed count and its tasks are known, so it's never half right.
    func taskCounts(for goal: Goal) -> TaskCounts? {
        guard let done = goal.completedTasks, let open = tasks.openCount(for: goal) else { return nil }
        return TaskCounts(done: done, open: open)
    }

    /// Completes the task and counts it in the contributions once the server has logged it.
    /// A task that was just completed or deleted is put back instead.
    func toggleTask(_ task: GoalTask) async {
        guard !tasks.isDone(task), !tasks.isDeleted(task) else { return await undoTask(task) }
        // Counted with the tick, not the reply, so the goal's total never dips while the server answers.
        goals.addCompleted(1, to: task.gid)
        guard let log = await tasks.complete(task) else {   // TaskStore already shows why it failed
            goals.addCompleted(-1, to: task.gid)
            return
        }
        contributions.addLog(log, for: task.gid)
    }

    /// Puts back a task that was just completed or deleted, and takes a completed one back out of the counts.
    func undoTask(_ task: GoalTask) async {
        let wasDone = tasks.isDone(task)   // undoing a deletion leaves the goal's count alone
        if wasDone { goals.addCompleted(-1, to: task.gid) }
        guard let log = await tasks.undo(task) else {
            if wasDone { goals.addCompleted(1, to: task.gid) }
            return
        }
        contributions.addLog(ContributionDay(date: log.date, count: -log.count), for: task.gid)
    }

    // MARK: - Inbox

    /// How many other things are due the same day as the suggestion: unfinished tasks from every goal, plus other
    /// visible suggestions. Tasks aren't counted until every goal's have loaded.
    func clashCount(for item: InboxItem) -> Int {
        let planned = tasks.tasks(dueOn: item.deadline, for: goals.goals) ?? []
        return planned.count { !tasks.isDone($0) } + inbox.clashCount(for: item)
    }

    /// Accepts the suggestions and shows the tasks they became.
    func acceptSuggestions(_ ids: Set<InboxItem.ID>) async {
        for task in await inbox.accept(ids) { tasks.add(task) }
    }

    /// Accepts one suggestion with what was changed on its page, and shows its task. False if it's still in the inbox.
    func acceptSuggestion(_ item: InboxItem, with form: TaskForm) async -> Bool {
        guard let task = await inbox.accept(item, with: form) else { return false }
        tasks.add(task)
        return true
    }

    // MARK: - Sign out

    func signOut(reason: String? = nil) {
        users.signOut(reason: reason)   // `onSignOut` clears the other stores
    }

    /// Empties every store that holds the user's data. UserStore drops its own when signing out.
    private func clearAll() {
        goals.reset()
        tasks.reset()
        contributions.reset()
        inbox.reset()
        preferences.reset()
    }
}
