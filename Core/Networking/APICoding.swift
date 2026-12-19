//
//  APICoding.swift
//  Dacite-UI
//
//  JSON settings shared by every request: snake_case keys and the backend's date format.
//

import Foundation

extension JSONDecoder {
    /// Server sends snake_case (`created_at`); Swift uses camelCase (`createdAt`).
    static let api: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { decoder in
            let text = try decoder.singleValueContainer().decode(String.self)
            guard let date = APIDate.parse(text) else {
                throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Unreadable date: \(text)"))
            }
            return date
        }
        return decoder
    }()
}

extension JSONEncoder {
    static let api: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
}

/// FastAPI sends Python datetimes: microseconds, and sometimes no time zone
/// (`2026-12-17T22:50:01.123456`). Apple's ISO 8601 parser wants at most milliseconds
/// and a zone, so trim the fraction and assume UTC when the zone is missing.
enum APIDate {
    private static let formatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    static func parse(_ text: String) -> Date? {
        var value = text
        if let regex = try? Regex(#"(\.\d{3})\d+"#) {
            value = value.replacing(regex) { String($0.output[1].substring ?? "") }
        }
        let hasZone = value.hasSuffix("Z") || value.range(of: #"[+-]\d{2}:?\d{2}$"#, options: .regularExpression) != nil
        if !hasZone { value += "Z" }
        if !value.contains(".") {
            value = value.replacingOccurrences(of: #"(\d{2}:\d{2}:\d{2})"#, with: "$1.000", options: .regularExpression)
        }
        return formatter.date(from: value)
    }
}
