import Foundation

/// Payload de `POST /v4/subscription/addCustomField` (envelopado em `fieldsRequest`).
///
/// Chaves opcionais sem valor são omitidas — a API v4 pede que ausência seja
/// omissão da chave, nunca `""`/`null`/`{}`. `custom_field` é obrigatório na
/// API e por isso vai sempre (inclusive `{}`); a validação fica com a API.
struct AddCustomField: Encodable {
    var app_token: String
    var identifier: String
    var registration: String?
    var custom_field: [String: Any]
    var email: String?
    var phone_number: String?
    var identity: [String: String]?

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(app_token, forKey: .app_token)
        try container.encode(identifier, forKey: .identifier)
        try container.encode(custom_field.mapValues { AnyCodable($0) }, forKey: .custom_field)
        try container.encodeIfPresent(registration.nonEmpty, forKey: .registration)
        try container.encodeIfPresent(email.nonEmpty, forKey: .email)
        try container.encodeIfPresent(phone_number.nonEmpty, forKey: .phone_number)

        if let identity, !identity.isEmpty {
            try container.encode(identity, forKey: .identity)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case app_token, identifier, registration, custom_field, email, phone_number, identity
    }
}

private extension Optional where Wrapped == String {
    /// `nil` para string ausente ou vazia — usado para omitir a chave no JSON.
    var nonEmpty: String? {
        guard let value = self, !value.isEmpty else { return nil }
        return value
    }
}
