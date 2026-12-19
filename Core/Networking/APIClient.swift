//
//  APIClient.swift
//  Dacite-UI
//
//  The one HTTP layer. It knows URLs, headers and JSON, nothing about users or goals.
//  Every failure leaves here as an `APIError`, so stores only ever handle one error type.
//

import Foundation

struct APIClient {
    let baseURL: URL
    /// Asked on every request, so a token saved after sign-in is picked up automatically.
    var tokenProvider: () -> String? = { nil }

    /// `path` is a plain route like "users/update". `query` becomes `?name=value&…`, each value encoded.
    func send<T: Decodable>(_ path: String, method: HTTPMethod = .get, query: [URLQueryItem] = [],
                            body: (any Encodable)? = nil) async throws -> T {
        var url = baseURL.appending(path: path)
        if !query.isEmpty { url.append(queryItems: query) }
        return try await send(url: url, method: method, body: body)
    }

    /// For routes with values in the path, like users/get/{username}/{password}.
    /// Each segment is percent-encoded on its own, so "/", "?", "#" and "%" inside a value stay part of it.
    func send<T: Decodable>(segments: [String], method: HTTPMethod = .get, body: (any Encodable)? = nil) async throws -> T {
        let url = segments.reduce(baseURL) { $0.appending(component: $1) }
        return try await send(url: url, method: method, body: body)
    }

    private func send<T: Decodable>(url: URL, method: HTTPMethod, body: (any Encodable)?) async throws -> T {
        let data = try await perform(request(url, method: method, body: body))
        do {
            return try JSONDecoder.api.decode(T.self, from: data)
        } catch {
            throw APIError.invalidResponse
        }
    }

    private func request(_ url: URL, method: HTTPMethod, body: (any Encodable)?) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = tokenProvider() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            request.httpBody = try JSONEncoder.api.encode(body)
        }
        return request
    }

    private func perform(_ request: URLRequest) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch let error as URLError {
            throw APIError.transport(error)
        }
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            throw APIErrorBody.error(status: http.statusCode, data: data)
        }
        return data
    }
}
