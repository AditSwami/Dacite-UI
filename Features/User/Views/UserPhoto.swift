//
//  UserPhoto.swift
//  Dacite-UI
//
//  A round profile photo with a small badge; tapping it opens the photo picker.
//  With no photo it shows a person placeholder and a plus. Long-press to remove the photo.
//

import PhotosUI
import SwiftUI

struct UserPhoto: View {
    let photo: Data?
    /// The picked image's data, or nil if the picker couldn't load it.
    let onPick: (Data?) -> Void
    let onRemove: () -> Void

    @State private var item: PhotosPickerItem?
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 104

    var body: some View {
        PhotosPicker(selection: $item, matching: .images) {
            ZStack(alignment: .bottomTrailing) {
                picture
                    .frame(width: size, height: size)
                    .clipShape(.circle)
                badge
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            if photo != nil {
                Button("Remove Photo", systemImage: "trash", role: .destructive, action: onRemove)
            }
        }
        .accessibilityLabel(photo == nil ? "Add profile photo" : "Change profile photo")
        .task(id: item) {
            guard let item else { return }
            let data = try? await item.loadTransferable(type: Data.self)
            // Cancelled means the view went away (perhaps by signing out): that isn't an unreadable photo.
            guard !Task.isCancelled else { return }
            onPick(data)
            self.item = nil
        }
    }

    @ViewBuilder private var picture: some View {
        if let photo, let image = UIImage(data: photo) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            Theme.raised.overlay {
                Image(systemName: "person.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.42)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
    }

    private var badge: some View {
        Image(systemName: photo == nil ? "plus" : "pencil")
            .font(.headline.bold())
            .foregroundStyle(Theme.onAccent)
            .frame(width: size * 0.3, height: size * 0.3)
            .background(Theme.accent, in: .circle)
            .overlay(Circle().stroke(Theme.background, lineWidth: 4))
    }
}
