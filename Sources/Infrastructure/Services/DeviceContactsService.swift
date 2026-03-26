import Contacts
import Foundation

enum DeviceContactsServiceError: LocalizedError {
    case accessDenied

    var errorDescription: String? {
        switch self {
        case .accessDenied:
            return "Contacts access was not granted."
        }
    }
}

@MainActor
final class DeviceContactsService: ContactsAuthorizationProviding, ContactsReading {
    private let store: CNContactStore

    init(store: CNContactStore = CNContactStore()) {
        self.store = store
    }

    func currentStatus() -> ContactsAuthorizationStatus {
        switch CNContactStore.authorizationStatus(for: .contacts) {
        case .authorized:
            return .authorized
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        case .notDetermined:
            return .notDetermined
        @unknown default:
            return .denied
        }
    }

    func requestAccess() async throws -> Bool {
        try await withCheckedThrowingContinuation { continuation in
            store.requestAccess(for: .contacts) { granted, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: granted)
                }
            }
        }
    }

    func fetchContacts() async throws -> [ContactSummary] {
        guard currentStatus() == .authorized else {
            throw DeviceContactsServiceError.accessDenied
        }

        let keys: [CNKeyDescriptor] = [
            CNContactIdentifierKey as CNKeyDescriptor,
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor
        ]

        let request = CNContactFetchRequest(keysToFetch: keys)
        request.sortOrder = .givenName

        var contacts: [ContactSummary] = []

        try store.enumerateContacts(with: request) { contact, _ in
            let name = CNContactFormatter.string(from: contact, style: .fullName)?.trimmingCharacters(in: .whitespacesAndNewlines)
            let resolvedName: String
            if let name, !name.isEmpty {
                resolvedName = name
            } else {
                resolvedName = "Unnamed Contact"
            }
            let firstPhone = contact.phoneNumbers.first?.value.stringValue
            let firstEmail = contact.emailAddresses.first.map { String($0.value) }

            contacts.append(
                ContactSummary(
                    id: contact.identifier,
                    fullName: resolvedName,
                    primaryPhoneNumber: firstPhone,
                    primaryEmailAddress: firstEmail
                )
            )
        }

        return contacts
    }
}
