//
//  APIErrorBody.swift
//  Dacite-UI
//
//  The two error shapes the backend sends, turned into one `APIError`:
//  - Dacite's own:  {"error": {"code": "username_taken", "message": "...", "details": null}}
//                   or, for bad fields, "details": [{"field": "body.title", "message": "..."}]
//  - FastAPI's:     {"detail": [{"loc": ["body", "username"], "msg": "..."}]}  (422)
//                   {"detail": "Method Not Allowed"}                            (404/405)
//

import Foundation

enum APIErrorBody {
    static func error(status: Int, data: Data) -> APIError {
        if let body = try? JSONDecoder().decode(DaciteErrorBody.self, from: data) {
            if let details = body.error.details, !details.isEmpty {
                // "body.title" -> "title": only the field's own name means something to the user.
                return .validation(details.map {
                    FieldError(field: $0.field.split(separator: ".").last.map(String.init) ?? "", message: $0.message)
                })
            }
            return .server(status: status, code: ErrorCode(body.error.code), message: body.error.message)
        }
        if let body = try? JSONDecoder().decode(FieldsErrorBody.self, from: data) {
            return .validation(body.detail.map { FieldError(field: $0.loc.last ?? "", message: $0.msg) })
        }
        let message = (try? JSONDecoder().decode(TextErrorBody.self, from: data))?.detail
        return .server(status: status, code: .unknown, message: message)
    }
}
