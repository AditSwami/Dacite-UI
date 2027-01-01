//
//  ErrorContext.swift
//  Dacite-UI
//
//  What the user was doing when a request failed. The same code can mean different
//  things: `unauthorized` is "wrong password" on sign-in but "session expired" elsewhere.
//

enum ErrorContext {
    case signIn
    case signUp
    case updateProfile
    case startGoal
    case general
}
