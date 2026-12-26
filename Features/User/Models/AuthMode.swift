//
//  AuthMode.swift
//  Dacite-UI
//
//  What the sign-in page is doing: signing in or creating an account, with the words for each.
//

enum AuthMode: String, CaseIterable, Identifiable {
    case signIn = "Sign In"
    case signUp = "Create Account"
    var id: Self { self }

    var title: String { self == .signIn ? "Welcome back" : "Create your account" }
    var subtitle: String {
        self == .signIn ? "Sign in to pick up today’s focus." : "One place for your goals and the tasks that move them."
    }
}
