//
//  DaciteErrorBody.swift
//  Dacite-UI
//
//  Dacite's own errors: {"error": {"code": "username_taken", "message": "..."}}
//

struct DaciteErrorBody: Decodable {
    struct Detail: Decodable {
        let code: String
        let message: String
    }

    let error: Detail
}
