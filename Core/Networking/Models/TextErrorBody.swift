//
//  TextErrorBody.swift
//  Dacite-UI
//
//  FastAPI's plain errors (404, 405): {"detail": "Method Not Allowed"}
//

struct TextErrorBody: Decodable {
    let detail: String
}
