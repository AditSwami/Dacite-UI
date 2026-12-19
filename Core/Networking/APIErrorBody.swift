//
//  APIErrorBody.swift
//  Dacite-UI
//
//  The two error shapes the backend sends, turned into one `APIError`:
//  - Dacite's own:  {"error": {"code": "username_taken", "message": "...", "details": null}}
//  - FastAPI's:     {"detail": [{"loc": ["body", "username"], "msg": "..."}]}  (422)
//                   {"detail": "Method Not Allowed"}                            (404/405)
//

import Foundation

enum APIErrorBody {
    static func error(status: Int, data: Data) -> APIError {
        if let body = try? JSONDecoder().decode(DaciteBody.self, from: data) {
            return .server(status: status, code: ErrorCode(body.error.code), message: body.error.message)
        }
        if let body = try? JSONDecoder().decode(FieldsBody.self, from: data) {
            return .validation(body.detail.map { FieldError(field: $0.loc.last ?? "", message: $0.msg) })
        }
        let message = (try? JSONDecoder().decode(TextBody.self, from: data))?.detail
        return .server(status: status, code: .unknown, message: message)
    }

    private struct DaciteBody: Decodable {
        struct Detail: Decodable { let code: String; let message: String }
        let error: Detail
    }

    private struct FieldsBody: Decodable {
        struct Item: Decodable { let loc: [String]; let msg: String }
        let detail: [Item]
    }

    private struct TextBody: Decodable { let detail: String }
}
