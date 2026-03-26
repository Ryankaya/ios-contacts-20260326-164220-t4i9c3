import Foundation

@MainActor
final class ContactsDashboardViewModel: ObservableObject {
    @Published private(set) var authorizationStatus: ContactsAuthorizationStatus
    @Published private(set) var contacts: [ContactSummary] = []
    @Published private(set) var statusMessage = "Check access status to begin."
    @Published private(set) var isLoading = false
    @Published var searchQuery = ""

    private let authorizationProvider: any ContactsAuthorizationProviding
    private let contactsReader: any ContactsReading
    private var hasLoaded = false

    init(
        authorizationProvider: any ContactsAuthorizationProviding,
        contactsReader: any ContactsReading
    ) {
        self.authorizationProvider = authorizationProvider
        self.contactsReader = contactsReader
        self.authorizationStatus = authorizationProvider.currentStatus()
    }

    var filteredContacts: [ContactSummary] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return contacts }

        return contacts.filter { contact in
            contact.fullName.localizedCaseInsensitiveContains(query)
                || (contact.primaryPhoneNumber?.localizedCaseInsensitiveContains(query) ?? false)
                || (contact.primaryEmailAddress?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        await refreshAuthorizationAndData()
    }

    func requestPermission() async {
        guard authorizationStatus == .notDetermined else {
            await refreshAuthorizationAndData()
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let granted = try await authorizationProvider.requestAccess()
            authorizationStatus = authorizationProvider.currentStatus()

            if granted {
                statusMessage = "Access granted. Loading contacts..."
                await refreshContacts()
            } else {
                statusMessage = "Access was not granted. Enable Contacts access in Settings."
                contacts = []
            }
        } catch {
            authorizationStatus = authorizationProvider.currentStatus()
            statusMessage = "Permission request failed: \(error.localizedDescription)"
        }
    }

    func refreshContacts() async {
        guard authorizationStatus == .authorized else {
            statusMessage = blockedMessage(for: authorizationStatus)
            contacts = []
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await contactsReader.fetchContacts()
            contacts = result

            if result.isEmpty {
                statusMessage = "No contacts found on this device/simulator."
            } else {
                statusMessage = "Loaded \(result.count) contact(s)."
            }
        } catch {
            statusMessage = "Failed to fetch contacts: \(error.localizedDescription)"
            contacts = []
        }
    }

    func refreshAuthorizationAndData() async {
        authorizationStatus = authorizationProvider.currentStatus()

        switch authorizationStatus {
        case .authorized:
            await refreshContacts()
        case .notDetermined:
            statusMessage = "Contacts access has not been requested yet."
            contacts = []
        case .denied, .restricted:
            statusMessage = blockedMessage(for: authorizationStatus)
            contacts = []
        }
    }

    private func blockedMessage(for status: ContactsAuthorizationStatus) -> String {
        switch status {
        case .denied:
            return "Access denied. Open Settings and grant Contacts access."
        case .restricted:
            return "Access restricted by parental controls or device policy."
        case .notDetermined:
            return "Contacts access has not been requested yet."
        case .authorized:
            return ""
        }
    }
}
