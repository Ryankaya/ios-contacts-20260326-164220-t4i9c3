import Foundation

enum ContactsAuthorizationStatus: Equatable {
    case notDetermined
    case authorized
    case denied
    case restricted

    var displayName: String {
        switch self {
        case .notDetermined:
            return "Not Determined"
        case .authorized:
            return "Authorized"
        case .denied:
            return "Denied"
        case .restricted:
            return "Restricted"
        }
    }
}
