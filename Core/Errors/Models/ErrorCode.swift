//
//  ErrorCode.swift
//  Dacite-UI
//
//  The backend's machine-readable error codes (`error.code`). Keep in step with
//  Dacite/Core/Service/Exceptions/Exceptions.py and the `code=` values raised in each Service.
//

enum ErrorCode: String {
    // Generic codes (Exceptions.py)
    case unauthorized = "unauthorized"            // 401: wrong password, missing or expired token
    case notFound = "not_found"                   // 404
    case uniqueViolation = "unique_violation"     // 409
    case valueMissing = "value_missing"           // 400
    case validationError = "validation_error"     // 422
    case internalError = "internal_error"         // 500

    // Specific codes raised by services
    case userNotFound = "user_not_found"          // 404 on sign-in or update
    case usernameTaken = "username_taken"         // 409 on sign-up or rename
    case userCreateFailed = "user_create_failed"  // 500
    case goalCreateFailed = "goal_create_failed"  // 500
    case goalDeleteFailed = "goal_delete_failed"  // 500
    case goalLimitReached = "goal_limit_reached"  // no free slot for another active goal
    case openSubtasks = "open_subtasks"           // 409 on completing a parent
    case databaseUnavailable = "database_unavailable" // 503

    /// A code this app doesn't know yet (or none at all).
    case unknown

    init(_ raw: String) {
        self = ErrorCode(rawValue: raw) ?? .unknown
    }
}
