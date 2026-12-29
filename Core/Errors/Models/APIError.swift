//
//  APIError.swift
//  Dacite-UI
//
//  Every way a request can fail. Raw facts only; ErrorMessages turns them into words.
//

import Foundation

enum APIError: Error {
    /// The backend answered with an error (4xx/5xx).
    case server(status: Int, code: ErrorCode, message: String?)
    /// FastAPI rejected the request body (422): one entry per bad field.
    case validation([FieldError])
    /// The request never got an answer: offline, server down, timed out.
    case transport(URLError)
    /// The answer wasn't the JSON we expected.
    case invalidResponse

    var status: Int? {
        if case .server(let status, _, _) = self { return status }
        if case .validation = self { return 422 }
        return nil
    }

    /// The token is missing, wrong or expired. Outside sign-in this means "sign in again".
    var isUnauthorized: Bool { status == 401 }

    /// The app dropped the request itself, usually because the user left the screen. Not worth a message.
    var isCancelled: Bool {
        if case .transport(let error) = self { return error.code == .cancelled }
        return false
    }
}
