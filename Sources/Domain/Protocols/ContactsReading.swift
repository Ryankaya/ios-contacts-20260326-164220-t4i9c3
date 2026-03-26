import Foundation

@MainActor
protocol ContactsReading: AnyObject {
    func fetchContacts() async throws -> [ContactSummary]
}
