//
//  AuthToken.swift
//  Dacite-UI
//
//  Which token a request sends. `none` is for signing in or up, where a refusal isn't an expired session.
//

enum AuthToken { case access, refresh, none }
