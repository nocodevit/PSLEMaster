import SwiftUI

public struct SupportFloatingButton: View {
    @State private var showForm = false

    public init() {}

    public var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button { showForm = true } label: {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(AppTheme.primaryColor)
                        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 80)
            }
        }
        .sheet(isPresented: $showForm) {
            SupportFormView()
        }
    }
}

struct SupportFormView: View {
    @StateObject private var vm = SupportViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                if vm.isSubmitted {
                    submittedView
                } else {
                    formFields
                }
            }
            .navigationTitle("Help & Feedback")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var formFields: some View {
        Group {
            Section("Contact") {
                TextField("Email address", text: $vm.email)
                    .textContentType(.emailAddress)
                    #if os(iOS)
                    .autocapitalization(.none)
                    #endif
            }

            Section("Category") {
                Picker("Category", selection: $vm.category) {
                    ForEach(TicketCategory.allCases, id: \.self) { cat in
                        Text(cat.rawValue).tag(cat)
                    }
                }
            }

            Section("Message") {
                TextEditor(text: $vm.message)
                    .frame(minHeight: 120)
            }

            if let error = vm.error {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                }
            }

            Section {
                Button {
                    Task { await vm.submit() }
                } label: {
                    if vm.isSubmitting {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Submit")
                            .frame(maxWidth: .infinity)
                    }
                }
                .disabled(!vm.isValid || vm.isSubmitting)
            }
        }
    }

    private var submittedView: some View {
        Section {
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.green)
                Text("Thank you!")
                    .font(.title2.bold())
                Text("We've received your message and will get back to you via email.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Submit Another") { vm.reset() }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical)
        }
    }
}
