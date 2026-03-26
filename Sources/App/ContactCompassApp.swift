import SwiftUI

@main
struct ContactCompassApp: App {
    @StateObject private var viewModel: ContactsDashboardViewModel

    init() {
        let container = AppContainer.live
        _viewModel = StateObject(wrappedValue: container.makeDashboardViewModel())
    }

    var body: some Scene {
        WindowGroup {
            ContactsDashboardView(viewModel: viewModel)
        }
    }
}
