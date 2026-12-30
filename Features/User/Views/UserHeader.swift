//
//  UserHeader.swift
//  Dacite-UI
//
//  The top of the Profile tab: the photo (or a placeholder to add one), username, member-since date.
//

import SwiftUI

struct UserHeader: View {
    let user: User
    @Environment(UserPreferencesStore.self) private var profile

    var body: some View {
        VStack(spacing: 12) {
            UserPhoto(photo: profile.photo,
                      onPick: { data in Task { await profile.setPhoto(data) } },
                      onRemove: { Task { await profile.removePhoto() } })
            VStack(spacing: 4) {
                Text(user.username)
                    .font(.title2.bold())
                    .foregroundStyle(Theme.textPrimary)
                Text("Member since \(user.createdAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
            }
            if let error = profile.photoError {
                MessageLabel(text: error).font(.footnote)
            }
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
    }
}
