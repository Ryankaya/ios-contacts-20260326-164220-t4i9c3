import Foundation

@MainActor
final class AppContainer {
    private let contactsService: DeviceContactsService

    static let live: AppContainer = {
        AppContainer(contactsService: DeviceContactsService())
    }()

    init(contactsService: DeviceContactsService) {
        self.contactsService = contactsService
    }

    func makeDashboardViewModel() -> ContactsDashboardViewModel {
        ContactsDashboardViewModel(
            authorizationProvider: contactsService,
            contactsReader: contactsService
        )
    }
}
