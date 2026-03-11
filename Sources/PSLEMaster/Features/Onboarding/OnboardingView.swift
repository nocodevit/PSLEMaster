import SwiftUI

public struct OnboardingView: View {
    @StateObject private var vm = OnboardingViewModel()
    let onComplete: () -> Void

    public init(onComplete: @escaping () -> Void) {
        self.onComplete = onComplete
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(AppTheme.primaryColor)

                    Text("Welcome to PSLE Master")
                        .font(.title.bold())

                    Text("Your AI-powered study companion")
                        .foregroundStyle(.secondary)

                    VStack(spacing: 16) {
                        TextField("Name", text: $vm.name)
                            .textFieldStyle(.roundedBorder)
                        TextField("Email", text: $vm.email)
                            .textFieldStyle(.roundedBorder)
                            .textContentType(.emailAddress)
                            #if os(iOS)
                            .autocapitalization(.none)
                            #endif
                        SecureField("Password", text: $vm.password)
                            .textFieldStyle(.roundedBorder)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Level")
                            .font(.headline)
                        Picker("Level", selection: $vm.selectedLevel) {
                            ForEach(PrimaryLevel.allCases, id: \.self) { level in
                                Text(level.displayName).tag(level)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Subjects")
                            .font(.headline)
                        ForEach(Subject.allCases) { subject in
                            Button {
                                vm.toggleSubject(subject)
                            } label: {
                                HStack {
                                    Image(systemName: subject.icon)
                                        .foregroundStyle(AppTheme.color(for: subject))
                                    Text(subject.rawValue)
                                    Spacer()
                                    if vm.selectedSubjects.contains(subject) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(.green)
                                    }
                                }
                                .padding()
                                .background(.regularMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if let error = vm.error {
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.caption)
                    }

                    Button {
                        Task {
                            await vm.signUp()
                            if vm.isComplete { onComplete() }
                        }
                    } label: {
                        if vm.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Get Started")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(!vm.isValid || vm.isLoading)
                }
                .padding()
            }
        }
    }
}
