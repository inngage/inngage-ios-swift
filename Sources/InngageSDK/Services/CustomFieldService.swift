import Foundation

/// Caso de uso de `addCustomField`: grava identifier, campos personalizados e
/// contato do subscriber sem efeito de sessão no backend.
final class CustomFieldService {
    private let api: APIClient
    private let session: InngageSession

    init(api: APIClient = DefaultAPIClient(), session: InngageSession = .shared) {
        self.api = api
        self.session = session
    }

    func addCustomField(
        appToken: String,
        identifier: String,
        customFields: [String: Any],
        email: String?,
        phoneNumber: String?,
        identity: [String: String]?
    ) async throws {
        // O registration da sessão permite à API reivindicar o subscriber
        // anônimo (UUID) deste device, em vez de criar um novo sem device.
        let registration = await session.registration

        let payload = AddCustomField(
            app_token: appToken,
            identifier: identifier,
            registration: registration,
            custom_field: customFields,
            email: email,
            phone_number: phoneNumber,
            identity: identity
        )

        do {
            try await api.postAddCustomField(payload)
        } catch {
            InngageLogger.log("❌ addCustomField failed: \(error)")
            throw error
        }

        // Só após sucesso: sendEvent e o reporte de abertura passam a usar o novo identifier.
        await session.updateIdentifier(identifier)
    }
}
