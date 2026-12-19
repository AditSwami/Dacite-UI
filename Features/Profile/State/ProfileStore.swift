//
//  ProfileStore.swift
//  Dacite-UI
//
//  Everything on the Profile screen that isn't the account itself: the photo, the stats
//  and the app settings. The account (username, password, sign out) stays in UserStore.
//

import Foundation
import Observation
import UserNotifications

@Observable @MainActor
final class ProfileStore {
    /// Longest side of the stored profile photo, in pixels.
    static let photoMaxPixels = 600

    private(set) var photo: Data?
    private(set) var photoError: String?
    private(set) var notificationsEnabled: Bool
    /// Set when notifications are switched on but iOS says no; ready to show.
    private(set) var notificationsError: String?

    private let goals: [GoalSummary]
    private let photos: ProfilePhotoRepository
    private let defaults: UserDefaults
    private var username: String?

    init(goals: [GoalSummary], photos: ProfilePhotoRepository? = nil, defaults: UserDefaults = .standard) {
        self.goals = goals
        self.photos = photos ?? ProfilePhotoRepository()
        self.defaults = defaults
        self.notificationsEnabled = defaults.bool(forKey: Keys.notifications)
    }

    // MARK: - Stats

    var stats: ProfileStats {
        ProfileStats(
            goalsCompleted: goals.filter { $0.total > 0 && $0.done >= $0.total }.count,
            tasksCompleted: goals.reduce(0) { $0 + $1.activity.values.reduce(0, +) }
        )
    }

    // MARK: - Photo

    /// Call whenever the signed-in username changes (sign in, rename, sign out).
    func userChanged(from oldName: String?, to newName: String?) {
        if let oldName, let newName, oldName != newName { photos.move(from: oldName, to: newName) }
        username = newName
        photo = newName.flatMap(photos.load(for:))
        photoError = nil
    }

    /// `raw` is the picked image's data, nil if the picker couldn't load it.
    func setPhoto(_ raw: Data?) {
        guard let username else { return }
        photoError = nil
        guard let small = raw?.jpegThumbnail(maxPixels: Self.photoMaxPixels) else {
            photoError = ErrorMessages.photoUnreadable
            return
        }
        do {
            try photos.save(small, for: username)
            photo = small
        } catch {
            photoError = ErrorMessages.photoUnreadable
        }
    }

    func removePhoto() {
        guard let username else { return }
        photos.delete(for: username)
        photo = nil
    }

    // MARK: - Settings

    /// Turning notifications on asks iOS for permission first; if it's refused, the switch stays off.
    func setNotifications(_ on: Bool) async {
        notificationsError = nil
        guard on else { return store(false) }
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])) ?? false
        store(granted)
        if !granted { notificationsError = ErrorMessages.notificationsDenied }
    }

    private func store(_ on: Bool) {
        notificationsEnabled = on
        defaults.set(on, forKey: Keys.notifications)
    }

    private enum Keys {
        static let notifications = "settings.notificationsEnabled"
    }
}
