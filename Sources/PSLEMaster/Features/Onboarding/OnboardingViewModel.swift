import Foundation

@MainActor
public final class OnboardingViewModel: ObservableObject {
    @Published public var name = ""
    @Published public var email = ""
    @Published public var password = ""
    @Published public var selectedLevel: PrimaryLevel = .p6
    @Published public var selectedSubjects: Set<Subject> = Set(Subject.allCases)
    @Published public var isLoading = false
    @Published public var error: String?
    @Published public var isComplete = false

    private let authService: AuthServiceProtocol

    public init(authService: AuthServiceProtocol = MockAuthService()) {
        self.authService = authService
    }

    public var isValid: Bool {
        !name.isEmpty && !email.isEmpty && !password.isEmpty && !selectedSubjects.isEmpty
    }

    public func signUp() async {
        guard isValid else {
            error = "Please fill in all fields"
            return
        }
        isLoading = true
        error = nil
        do {
            _ = try await authService.signUp(email: email, password: password, name: name)
            isComplete = true
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }

    public func toggleSubject(_ subject: Subject) {
        if selectedSubjects.contains(subject) {
            if selectedSubjects.count > 1 {
                selectedSubjects.remove(subject)
            }
        } else {
            selectedSubjects.insert(subject)
        }
    }
}
