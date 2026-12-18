//
//  Config.swift
//  Dacite-UI
//

import Foundation

enum Config {
    /// The backend's base URL, from `API_BASE_URL`.
    ///
    /// Looked up in Info.plist first. Secrets.xcconfig isn't connected to the build settings
    /// (and xcconfig treats `//` as a comment, which cuts `http://…` short), so as a fallback
    /// this reads the copy of Secrets.xcconfig that's bundled into the app as a resource.
    static let apiBaseURL: URL = {
        if let raw = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
           let url = parse(raw) {
            return url
        }
        if let file = Bundle.main.url(forResource: "Secrets", withExtension: "xcconfig"),
           let text = try? String(contentsOf: file, encoding: .utf8),
           let line = text.split(whereSeparator: \.isNewline).first(where: { $0.hasPrefix("API_BASE_URL") }),
           let equals = line.firstIndex(of: "="),
           let url = parse(String(line[line.index(after: equals)...])) {
            return url
        }
        fatalError("API_BASE_URL is missing. Set it in Secrets.xcconfig.")
    }()

    private static func parse(_ raw: String) -> URL? {
        let value = raw.trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: "\"")))
        guard !value.isEmpty, let url = URL(string: value), url.scheme != nil else { return nil }
        return url
    }
}
