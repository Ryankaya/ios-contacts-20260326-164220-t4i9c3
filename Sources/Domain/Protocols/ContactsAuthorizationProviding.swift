import Foundation

@MainActor
protocol ContactsAuthorizationProviding: AnyObject {
    func currentStatus() -> ContactsAuthorizationStatus
    func requestAccess() async throws -> Bool
}
