import Foundation
import XCTest
@testable import ContactCompass

@MainActor
private final class StubContactsReader: ContactsReading {
    var contacts: [ContactSummary]
    var shouldThrow = false

    init(contacts: [ContactSummary]) {
        self.contacts = contacts
    }

    func fetchContacts() async throws -> [ContactSummary] {
        if shouldThrow {
            throw NSError(domain: "ContactsTest", code: 1)
        }
        return contacts
    }
}

@MainActor
private final class StubAuthorizationProvider: ContactsAuthorizationProviding {
    var status: ContactsAuthorizationStatus
    var grantOnRequest: Bool

    init(status: ContactsAuthorizationStatus, grantOnRequest: Bool = false) {
        self.status = status
        self.grantOnRequest = grantOnRequest
    }

    func currentStatus() -> ContactsAuthorizationStatus {
        status
    }

    func requestAccess() async throws -> Bool {
        if grantOnRequest {
            status = .authorized
            return true
        }
        status = .denied
        return false
    }
}

@MainActor
final class ContactsDashboardViewModelTests: XCTestCase {
    func testLoadIfNeededAuthorizedFetchesContacts() async {
        let authProvider = StubAuthorizationProvider(status: .authorized)
        let reader = StubContactsReader(
            contacts: [ContactSummary(id: "1", fullName: "Alex Johnson", primaryPhoneNumber: "555-0100")]
        )

        let viewModel = ContactsDashboardViewModel(
            authorizationProvider: authProvider,
            contactsReader: reader
        )

        await viewModel.loadIfNeeded()

        XCTAssertEqual(viewModel.authorizationStatus, .authorized)
        XCTAssertEqual(viewModel.contacts.count, 1)
        XCTAssertEqual(viewModel.contacts.first?.fullName, "Alex Johnson")
    }

    func testRequestPermissionTransitionsToDeniedWhenNotGranted() async {
        let authProvider = StubAuthorizationProvider(status: .notDetermined, grantOnRequest: false)
        let reader = StubContactsReader(contacts: [])

        let viewModel = ContactsDashboardViewModel(
            authorizationProvider: authProvider,
            contactsReader: reader
        )

        await viewModel.requestPermission()

        XCTAssertEqual(viewModel.authorizationStatus, .denied)
        XCTAssertTrue(viewModel.contacts.isEmpty)
    }
}
