//
//  FieldError.swift
//  Dacite-UI
//
//  One field the backend rejected, and why.
//

struct FieldError: Equatable {
    let field: String
    let message: String
}
