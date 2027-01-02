//
//  ErrorMessages.swift
//  Dacite-UI
//
//  The single place that turns errors into text people see. To change a message or
//  handle a new backend code, edit this file only.
//

import Foundation

enum ErrorMessages {
    static func text(for error: Error, in context: ErrorContext) -> String {
        guard let error = error as? APIError else { return generic }
        switch error {
        case .server(let status, let code, let message):
            return server(code: code, status: status, message: message, context: context)
        case .validation(let fields):
            return validation(fields)
        case .transport(let error):
            return transport(error)
        case .invalidResponse:
            return "Dacite sent an answer the app couldn't read. Try again, or update the app."
        }
    }

    static func replacement(_ error: Error, queued: Bool, unchecked: Bool) -> String {
        let reason = text(for: error, in: .general)
        if unchecked {
            return reason + " The replacement couldn’t be checked. Refresh Today and check the Queue before trying again."
        }
        return queued ? reason + " The goal you picked is now in the queue." : reason
    }

    static let generic = "Something went wrong. Try again."
    static let contributionsUnavailable = "Could not pull contribution graph"
    static let sessionExpired = "Your session expired. Sign in again."
    static let photoUnreadable = "Couldn't use that photo. Try a different one."
    static let notificationsDenied = "Notifications are off for Dacite. Turn them on in Settings → Notifications."
    static let reminderFailed = "The reminder couldn't be set. Try again."

    // MARK: - Backend codes

    private static func server(code: ErrorCode, status: Int, message: String?, context: ErrorContext) -> String {
        switch (code, context) {
        case (.userNotFound, .signIn), (.notFound, .signIn):
            "There's no account with that username. Check the spelling, or create an account."
        case (.unauthorized, .signIn):
            "That password isn't right. Try again."
        case (.unauthorized, _):
            sessionExpired
        case (.usernameTaken, _), (.uniqueViolation, .signUp), (.uniqueViolation, .updateProfile):
            "That username is taken. Try another one."
        case (.userNotFound, _):
            "Your account couldn't be found. Sign in again."
        case (.notFound, _):
            "That item no longer exists. Pull to refresh."
        case (.valueMissing, _):
            "Something required is missing. Fill in every field and try again."
        case (.validationError, _):
            message ?? "Some of the details aren't valid. Check them and try again."
        case (.userCreateFailed, _):
            "Your account couldn't be created. Try again in a moment."
        case (.goalCreateFailed, _):
            "The goal couldn't be saved. Try again in a moment."
        case (.goalDeleteFailed, _):
            "The goal couldn't be deleted. Try again in a moment."
        case (.goalLimitReached, .startGoal):
            "You already have the most active goals allowed. Finish one first."
        case (.goalLimitReached, _):
            // No number here: the limit is GoalStore's, and Core doesn't reach into a feature.
            "You already have the most active goals allowed. Finish one, or add this one to the queue."
        case (.databaseUnavailable, _):
            "Dacite can't reach its database right now. Try again shortly."
        default:
            byStatus(status, message: message)
        }
    }

    /// Codes the app doesn't know yet: fall back on the HTTP status.
    private static func byStatus(_ status: Int, message: String?) -> String {
        if status != 404, status != 405, (400...499).contains(status), let message { return message }
        return switch status {
        case 404, 405: "This feature isn't available on the server yet. Update the app or the backend."
        case 500...599: "Dacite had a problem on its side (\(status)). Try again shortly."
        default: generic
        }
    }

    // MARK: - FastAPI field validation (422)

    private static func validation(_ fields: [FieldError]) -> String {
        guard let first = fields.first else { return "Some of the details aren't valid." }
        let field = first.field.replacingOccurrences(of: "_", with: " ").capitalized
        return "\(field): \(first.message)."
    }

    // MARK: - No answer from the server

    private static func transport(_ error: URLError) -> String {
        switch error.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            "You're offline. Connect to the internet and try again."
        case .timedOut:
            "Dacite took too long to answer. Try again."
        case .cannotConnectToHost, .cannotFindHost, .dnsLookupFailed:
            "Can't reach the Dacite server. Make sure it's running, then try again."
        case .cancelled:
            "The request was cancelled."
        default:
            "Couldn't connect to Dacite. Try again."
        }
    }
}
