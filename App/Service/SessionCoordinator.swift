//
//  SessionCoordinator.swift
//  Dacite-UI
//
//  Runs the steps that span several features: sign in or up, then load the user's goals,
//  tasks and contributions together; load them again on a refresh; sign out and clear them all;
//  complete or undo a task and update the contributions. Each store still only
//  changes its own state; this class only calls their methods.
//

import Foundation
import Observation

@Observable @MainActor
final class SessionCoordinator {
    private let users: UserStore
    private let goals: GoalStore
    private let tasks: TaskStore
    private let contributions: ContributionStore

    init(users: UserStore, goals: GoalStore, tasks: TaskStore, contributions: ContributionStore) {
        self.users = users
        self.goals = goals
        self.tasks = tasks
        self.contributions = contributions
    }

    // MARK: - Sign in / sign up
    
    func launch() async {
        await users.launchSignIn()
        guard users.user != nil else { return }
        await loadAll()
    }

    /// Signs in or creates the account, then loads everything the user needs.
    func submit(_ form: AuthForm) async {
        await users.submit(form)
        guard users.user != nil else { return }   // UserStore already shows why it failed
        await loadAll()
    }

    /// Loads goals, tasks and contributions side by side.
    func loadAll() async {
        await contributions.load()
        await goals.getAll()
        await tasks.loadTodaysTasks()
    }

    /// Loads one goal's tasks and progress line again.
    func reload(_ goal: Goal) async {
        await tasks.loadTasks(for: goal)
        await contributions.loadGoalDays(for: goal.id)
    }

    // MARK: - Tasks

    /// Completes the task and counts it in the contributions once the server has logged it.
    /// A task that was just completed or deleted is put back instead.
    func toggleTask(_ task: GoalTask) async {
        guard !tasks.isDone(task), !tasks.isDeleted(task) else { return await undoTask(task) }
        guard let log = await tasks.complete(task) else { return }   // TaskStore already shows why it failed
        contributions.addLog(log, for: task.gid)
    }

    /// Puts back a task that was just completed or deleted, and takes a completed one back out of the contributions.
    func undoTask(_ task: GoalTask) async {
        guard let log = await tasks.undo(task) else { return }
        contributions.addLog(ContributionDay(date: log.date, count: -log.count), for: task.gid)
    }

    // MARK: - Sign out

    func signOut(reason: String? = nil) {
        users.signOut(reason: reason)
        // TODO(Adit): clear the other stores so the next user doesn't see this one's data:
        // each store needs a `reset()` (goals, tasks, contributions, and the preferences photo).
        // UserStore also signs itself out on a 401 (renaming, changing the password) without
        // coming through here; route those through this method so everything gets cleared.
    }
}
