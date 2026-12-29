//
//  UserPreferencesStore.swift
//  Dacite-UI
//
//  The signed-in user's photo and app settings. The account itself (username, password,
//  sign out) stays in UserStore; goal stats live in GoalStore.
//  Nothing is saved on the device: the photo and settings last for this run of the app only.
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

    private var username: String?

    // MARK: - Photo

    /// Call whenever the signed-in username changes (sign in, rename, sign out).
    func userChanged(from oldName: String?, to newName: String?) {
        username = newName
        // Signing out drops the photo and settings, so the next user doesn't inherit them.
        if newName == nil {
            photo = nil
            notificationsEnabled = false
            notificationsError = nil
        }
        photoError = nil
    }

    /// `raw` is the picked image's data, nil if the picker couldn't load it.
    func setPhoto(_ raw: Data?) {
        guard username != nil else { return }
        photoError = nil
        guard let small = raw?.jpegThumbnail(maxPixels: Self.photoMaxPixels) else {
            photoError = ErrorMessages.photoUnreadable
            return
        }
        photo = small
    }

    func removePhoto() {
        photo = nil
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
