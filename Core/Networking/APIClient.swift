//
//  APIClient.swift
//  Dacite-UI
//
//  One generic HTTP layer. It knows about URLs, headers and JSON, nothing about users or goals.
//

import Foundation

enum HTTPMethod: String {
    case get = "GET", post = "POST", put = "PUT", delete = "DELETE"
}

struct APIClient {
    let baseURL: URL
    /// Asked on every request, so a token saved after sign-in is picked up automatically.
    var tokenProvider: () -> String? = { nil }

    func send<T: Decodable>(_ path: String, method: HTTPMethod = .get, body: (any Encodable)? = nil) async throws -> T {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = tokenProvider() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            request.httpBody = try JSONEncoder.api.encode(body)
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            let detail = try? JSONDecoder.api.decode(APIErrorBody.self, from: data).error
            throw APIError.server(status: http.statusCode, code: detail?.code, message: detail?.message)
        }
        return try JSONDecoder.api.decode(T.self, from: data)
    }
}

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
