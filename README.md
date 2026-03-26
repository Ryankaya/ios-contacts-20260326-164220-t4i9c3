# ios-contacts-20260326-164220-t4i9c3

A production-style SwiftUI iOS demo app (MVVM + layered architecture) that showcases the **Contacts** framework.

## Selected Feature
- **Contacts** (`CNContactStore`) for runtime authorization and reading device contacts.

## Architecture
- `Sources/Domain`: contact models and feature protocols.
- `Sources/Application`: `ContactsDashboardViewModel` orchestration.
- `Sources/Infrastructure`: `DeviceContactsService` wrapping `CNContactStore`.
- `Sources/Presentation`: SwiftUI dashboard for requesting access and browsing contacts.
- `Sources/App`: dependency container and app bootstrap.

## What The App Demonstrates
- Reads current Contacts permission state at launch.
- Requests Contacts authorization from the user.
- Fetches and displays contact names with primary phone/email values.
- Filters loaded contacts through a SwiftUI searchable list.

## Apple Documentation Links Used
- [Contacts](https://developer.apple.com/documentation/contacts)
- [CNContactStore](https://developer.apple.com/documentation/contacts/cncontactstore)
- [requestAccess(for:completionHandler:)](https://developer.apple.com/documentation/contacts/cncontactstore/requestaccess(for:completionhandler:))

## Run Notes
1. Generate the Xcode project with `xcodegen generate`.
2. Build/run on iOS 17+.
3. Tap **Request Contacts Access** and grant permission.
4. Tap **Refresh Contacts** to fetch the latest contacts from `CNContactStore`.
