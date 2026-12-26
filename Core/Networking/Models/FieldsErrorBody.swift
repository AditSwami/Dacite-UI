//
//  FieldsErrorBody.swift
//  Dacite-UI
//
//  FastAPI's 422 errors: {"detail": [{"loc": ["body", "username"], "msg": "..."}]}
//

struct FieldsErrorBody: Decodable {
    struct Item: Decodable {
        let loc: [String]
        let msg: String
    }

    let detail: [Item]
}
