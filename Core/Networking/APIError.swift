//
//  APIError.swift
//  Dacite-UI
//

import Foundation

/// The backend's error body: `{"error": {"code": "...", "message": "..."}}`.
struct APIErrorBody: Decodable {
    struct Detail: Decodable {
        let code: String
        let message: String
    }
    let error: Detail
}

enum APIError: LocalizedError {
    case invalidResponse
    /// A 4xx/5xx with the backend's own code and message.
    case server(status: Int, code: String?, message: String?)

    var status: Int? {
        if case .server(let status, _, _) = self { return status }
        return nil
    }

    var code: String? {
        if case .server(_, let code, _) = self { return code }
        return nil
    }

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "The server sent an unexpected response."
        case .server(_, "unauthorized", _), .server(_, "not_found", _):
            "Incorrect username or password."
        case .server(_, "unique_violation", _):
            "That username is already taken."
        case .server(_, _, let message?):
            message
        case .server(let status, _, nil):
            "Something went wrong (\(status)). Try again."
        }
    }
}
