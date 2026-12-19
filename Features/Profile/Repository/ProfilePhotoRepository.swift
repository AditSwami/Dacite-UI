//
//  ProfilePhotoRepository.swift
//  Dacite-UI
//
//  Reads and writes the profile photo on this device. The backend has no photo field yet,
//  so the photo is a JPEG in Application Support, one file per username.
//

import Foundation

struct ProfilePhotoRepository {
    var directory: URL = .applicationSupportDirectory.appending(path: "ProfilePhotos", directoryHint: .isDirectory)

    func load(for username: String) -> Data? {
        try? Data(contentsOf: url(for: username))
    }

    func save(_ data: Data, for username: String) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: url(for: username), options: .atomic)
    }

    func delete(for username: String) {
        try? FileManager.default.removeItem(at: url(for: username))
    }

    func move(from oldName: String, to newName: String) {
        guard let data = load(for: oldName) else { return }
        try? save(data, for: newName)
        delete(for: oldName)
    }

    private func url(for username: String) -> URL {
        let safe = username.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? username
        return directory.appending(path: "\(safe).jpg")
    }
}
