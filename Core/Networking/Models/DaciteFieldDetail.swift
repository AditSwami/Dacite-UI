//
//  DaciteFieldDetail.swift
//  Dacite-UI
//
//  One entry of a Dacite error's `details`: {"field": "body.title", "message": "..."}
//

struct DaciteFieldDetail: Decodable {
    let field: String
    let message: String
}
