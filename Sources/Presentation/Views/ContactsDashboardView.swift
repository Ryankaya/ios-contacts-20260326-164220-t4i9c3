import SwiftUI

struct ContactsDashboardView: View {
    @ObservedObject var viewModel: ContactsDashboardViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Feature Status") {
                    metricRow(label: "Authorization", value: viewModel.authorizationStatus.displayName)
                    metricRow(label: "Total Contacts", value: "\(viewModel.contacts.count)")

                    Text(viewModel.statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Actions") {
                    Button("Request Contacts Access") {
                        Task { await viewModel.requestPermission() }
                    }
                    .disabled(viewModel.isLoading)

                    Button(viewModel.isLoading ? "Refreshing..." : "Refresh Contacts") {
                        Task { await viewModel.refreshAuthorizationAndData() }
                    }
                    .disabled(viewModel.isLoading)
                }

                if viewModel.authorizationStatus == .authorized {
                    Section("Contacts") {
                        if viewModel.filteredContacts.isEmpty {
                            Text("No contacts match your search.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(viewModel.filteredContacts) { contact in
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(contact.fullName)
                                        .font(.headline)

                                    if let phone = contact.primaryPhoneNumber, !phone.isEmpty {
                                        Text(phone)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }

                                    if let email = contact.primaryEmailAddress, !email.isEmpty {
                                        Text(email)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 3)
                            }
                        }
                    }
                }

                Section("How To Validate") {
                    Text("Grant Contacts access when prompted, then use Refresh Contacts to load names, phone numbers, and emails from the device contact store.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Contact Compass")
            .searchable(text: $viewModel.searchQuery, prompt: "Search name, phone, or email")
        }
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    @ViewBuilder
    private func metricRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundStyle(.primary)
                .monospacedDigit()
        }
        .font(.subheadline)
    }
}
