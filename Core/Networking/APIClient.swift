//
//  APIClient.swift
//  Dacite-UI
//
//  The one HTTP layer: URLs, headers and JSON. Every failure leaves here as an `APIError`.
//

import Foundation

struct APIClient {
    let baseURL: URL
    let tokens: TokenStore
    static let timoutRequest: TimeInterval = 15

    private static let urlSession: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = timoutRequest
        return URLSession(configuration: configuration)
    }()

    /// For plain routes, like "users/update".
    func send<T: Decodable>(
        _ path: String,
        method: HTTPMethod = .get,
        query: [URLQueryItem] = [],
        body: (any Encodable)? = nil,
        auth: AuthToken = .access
    ) async throws -> T {
        var url = baseURL.appending(path: path)
        if !query.isEmpty { url.append(queryItems: query) }
        return try await send(url: url, method: method, body: body, auth: auth)
    }

    /// For routes with values in the path. Encodes each segment, so a "/" in a password is safe.
    func send<T: Decodable>(
        segments: [String],
        method: HTTPMethod = .get,
        body: (any Encodable)? = nil,
        auth: AuthToken = .access
    ) async throws -> T {
        let url = segments.reduce(baseURL) { $0.appending(component: $1) }
        return try await send(url: url, method: method, body: body, auth: auth)
    }

    // MARK: - Private

    private func send<T: Decodable>(
        url: URL, method: HTTPMethod, body: (any Encodable)?, auth: AuthToken
    ) async throws -> T {
        let data = try await perform(request(url, method: method, body: body, auth: auth))
        do {
            return try JSONDecoder.api.decode(T.self, from: data)
        } catch {
            throw APIError.invalidResponse
        }
    }

    private func request(
        _ url: URL, method: HTTPMethod, body: (any Encodable)?, auth: AuthToken
    ) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = tokens.value(for: auth) {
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
            (data, response) = try await Self.urlSession.data(for: request)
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
