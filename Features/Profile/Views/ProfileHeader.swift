//
//  ProfileHeader.swift
//  Dacite-UI
//
//  The top of the Profile screen: the photo (or a placeholder to add one), username, member-since date.
//

import SwiftUI

struct ProfileHeader: View {
    let user: User
    @Environment(ProfileStore.self) private var profile

    var body: some View {
        VStack(spacing: 12) {
            ProfileAvatar(photo: profile.photo,
                          onPick: profile.setPhoto,
                          onRemove: profile.removePhoto)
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
