import Foundation

struct ContactSummary: Identifiable, Equatable {
    let id: String
    let fullName: String
    let primaryPhoneNumber: String?
    let primaryEmailAddress: String?

    init(
        id: String,
        fullName: String,
        primaryPhoneNumber: String? = nil,
        primaryEmailAddress: String? = nil
    ) {
        self.id = id
        self.fullName = fullName
        self.primaryPhoneNumber = primaryPhoneNumber
        self.primaryEmailAddress = primaryEmailAddress
    }
}
