//
//  DaciteErrorBody.swift
//  Dacite-UI
//
//  Dacite's own errors: {"error": {"code": "username_taken", "message": "...", "details": ...}}
//

struct DaciteErrorBody: Decodable {
    struct Detail: Decodable {
        let code: String
        let message: String
        /// The bad fields of a validation error; nil for any other error.
        let details: [DaciteFieldDetail]?

        private enum CodingKeys: String, CodingKey { case code, message, details }

        init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            code = try values.decode(String.self, forKey: .code)
            message = try values.decode(String.self, forKey: .message)
            // `details` of another shape must not cost us the code and message.
            details = try? values.decodeIfPresent([DaciteFieldDetail].self, forKey: .details)
        }
    }

    let error: Detail
}
