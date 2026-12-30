//
//  UserPreferencesStore.swift
//  Dacite-UI
//
//  The signed-in user's photo and app settings. The account itself (username, password,
//  sign out) and the totals stay in UserStore.
//  The app saves nothing itself: the photo is kept on the server, and the daily reminder is read back
//  from the notification iOS has scheduled.
//

import Foundation
import Observation
import UserNotifications

@Observable @MainActor
final class UserPreferencesStore {
    /// Longest side of the profile photo, in pixels.
    static let photoMaxPixels = 600
    /// When the daily reminder goes off until the user picks a time.
    static let defaultReminderTime = DateComponents(hour: 9, minute: 0)
    private static let reminderID = "daily-reminder"

    private(set) var photo: Data?
    private(set) var photoError: String?
    private(set) var reminderOn = false
    /// Only the hour and minute matter.
    private(set) var reminderTime = UserPreferencesStore.date(at: UserPreferencesStore.defaultReminderTime)
    /// Set when the reminder can't be turned on; ready to show.
    private(set) var reminderError: String?
    /// Goes up with every change, so the last one wins.
    @ObservationIgnored private var reminderChange = 0

    private let repo: UserRepository
    /// The photo the server last confirmed, put back when a change fails.
    @ObservationIgnored private var savedPhoto: Data?
    /// The newest change being sent. Each one waits for the one before, so the server ends on the last.
    @ObservationIgnored private var sending: Task<Void, Never>?
    @ObservationIgnored private var pendingChanges = 0
    @ObservationIgnored private var photoChange = 0
    /// Goes up on every reset, so one user's photo never reaches the next.
    @ObservationIgnored private var generation = 0

    init(repo: UserRepository) {
        self.repo = repo
    }

    // MARK: - Photo

    /// A failed load keeps what's there. An answer that a change may have overtaken is dropped.
    func loadPhoto() async {
        guard pendingChanges == 0 else { return }
        let owner = generation, change = photoChange
        do {
            let loaded = try await repo.photo()
            guard owner == generation, change == photoChange else { return }
            photo = loaded
            savedPhoto = loaded
            photoError = nil   // what couldn't be saved is settled: this is what the server has
        } catch {
            // Nothing to say: the picture already on screen stays.
        }
    }

    /// `raw` is the picked image's data, nil if the picker couldn't load it.
    func setPhoto(_ raw: Data?) async {
        photoError = nil
        guard let small = raw?.jpegThumbnail(maxPixels: Self.photoMaxPixels) else {
            photoError = ErrorMessages.photoUnreadable
            return
        }
        await replacePhoto(with: small)
    }

    func removePhoto() async {
        await replacePhoto(with: nil)
    }

    /// Shows the new photo at once, then sends it after any change still on its way.
    private func replacePhoto(with new: Data?) async {
        photo = new
        photoError = nil
        photoChange += 1
        pendingChanges += 1
        let owner = generation, change = photoChange, earlier = sending
        let task = Task {
            await earlier?.value
            await send(new, change: change, owner: owner)
        }
        sending = task
        await task.value
    }

    private func send(_ new: Data?, change: Int, owner: Int) async {
        guard owner == generation else { return }   // signed out while waiting: never send it for someone else
        do {
            var saved: Data?
            if let new { saved = try await repo.update(photo: new) } else { try await repo.deletePhoto() }
            guard owner == generation else { return }
            savedPhoto = saved
        } catch {
            guard owner == generation else { return }
            // A newer change replaces this one, so only the last one's failure shows.
            if change == photoChange {
                photo = savedPhoto
                photoError = ErrorMessages.text(for: error, in: .updateProfile)
            }
        }
        pendingChanges -= 1
    }

    // MARK: - Daily reminder

    /// Reads whether the reminder is on, and its time, from what iOS has scheduled.
    /// It counts as off if permission for notifications has been withdrawn.
    func loadReminder() async {
        let change = reminderChange
        let center = UNUserNotificationCenter.current()
        let status = await center.notificationSettings().authorizationStatus
        let pending = await center.pendingNotificationRequests()
        guard change == reminderChange else { return }   // changed while reading: that answer is newer
        let trigger = pending.first { $0.identifier == Self.reminderID }?.trigger as? UNCalendarNotificationTrigger
        if let trigger { reminderTime = Self.date(at: trigger.dateComponents) }
        reminderOn = trigger != nil && status != .denied && status != .notDetermined
    }

    /// Turning it on asks iOS for permission first; if it's refused, the switch stays off.
    func setReminder(_ on: Bool) async {
        guard on else { return turnOffReminder() }
        reminderChange += 1
        let change = reminderChange
        reminderError = nil
        reminderOn = true
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard change == reminderChange else { return }
        guard granted else {
            reminderOn = false
            reminderError = ErrorMessages.notificationsDenied
            return
        }
        reminderOn = true
        await scheduleReminder()
    }

    func setReminderTime(_ time: Date) async {
        reminderTime = time
        guard reminderOn else { return }
        reminderChange += 1
        await scheduleReminder()
    }

    /// Removes the scheduled notification. Also used on sign-out.
    func turnOffReminder() {
        reminderChange += 1
        reminderOn = false
        reminderError = nil
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.reminderID])
    }

    /// Schedules the repeating notification; the fixed identifier replaces the one already there.
    private func scheduleReminder() async {
        let change = reminderChange
        let content = UNMutableNotificationContent()
        content.title = "Today’s focus"
        content.body = "Pick one task and finish it."
        content.sound = .default
        let time = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        do {
            try await UNUserNotificationCenter.current()
                .add(UNNotificationRequest(identifier: Self.reminderID, content: content, trigger: trigger))
        } catch {
            guard change == reminderChange else { return }
            reminderOn = false
            reminderError = ErrorMessages.reminderFailed
        }
    }

    /// Today at that hour and minute, for the time picker.
    private static func date(at time: DateComponents) -> Date {
        Calendar.current.date(bySettingHour: time.hour ?? 0, minute: time.minute ?? 0, second: 0, of: .now) ?? .now
    }

    // MARK: - Sign out

    /// Forgets the signed-in user's photo and settings, so the next user doesn't inherit them.
    /// The scheduled reminder stays: signing out removes it with `turnOffReminder()`.
    func reset() {
        generation += 1
        photo = nil
        savedPhoto = nil
        photoError = nil
        sending = nil
        pendingChanges = 0
        reminderChange += 1
        reminderOn = false
        reminderTime = Self.date(at: Self.defaultReminderTime)
        reminderError = nil
    }
}
