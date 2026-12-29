//
//  UserPreferencesStore.swift
//  Dacite-UI
//
//  The signed-in user's photo and app settings. The account itself (username, password,
//  sign out) and the totals stay in UserStore.
//  Nothing is saved on the device: the photo is kept on the server, the settings last for this run of the app only.
//

import Foundation
import Observation
import UserNotifications

@Observable @MainActor
final class UserPreferencesStore {
    /// Longest side of the profile photo, in pixels.
    static let photoMaxPixels = 600

    private(set) var photo: Data?
    private(set) var photoError: String?
    private(set) var notificationsEnabled = false
    /// Set when notifications are switched on but iOS says no; ready to show.
    private(set) var notificationsError: String?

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
        await change(to: small)
    }

    func removePhoto() async {
        await change(to: nil)
    }

    /// Shows the new photo at once, then sends it after any change still on its way.
    private func change(to new: Data?) async {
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

    // MARK: - Sign out

    /// Forgets the signed-in user's photo and settings, so the next user doesn't inherit them.
    func reset() {
        generation += 1
        photo = nil
        savedPhoto = nil
        photoError = nil
        sending = nil
        pendingChanges = 0
        notificationsEnabled = false
        notificationsError = nil
    }

    // MARK: - Settings

    /// Turning notifications on asks iOS for permission first; if it's refused, the switch stays off.
    func setNotifications(_ on: Bool) async {
        notificationsError = nil
        guard on else { return notificationsEnabled = false }
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])) ?? false
        notificationsEnabled = granted
        if !granted { notificationsError = ErrorMessages.notificationsDenied }
    }
}
