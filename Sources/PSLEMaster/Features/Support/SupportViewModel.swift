import Foundation

@MainActor
public final class SupportViewModel: ObservableObject {
    @Published public var email = ""
    @Published public var message = ""
    @Published public var category: TicketCategory = .question
    @Published public var isSubmitting = false
    @Published public var isSubmitted = false
    @Published public var error: String?
    @Published public var tickets: [SupportTicket] = []

    private let supportService: SupportServiceProtocol

    public init(supportService: SupportServiceProtocol = MockSupportService()) {
        self.supportService = supportService
    }

    public var isValid: Bool {
        !email.isEmpty && email.contains("@") && !message.isEmpty
    }

    public func submit() async {
        guard isValid else {
            error = "Please enter a valid email and message."
            return
        }
        isSubmitting = true
        error = nil
        do {
            _ = try await supportService.submitTicket(email: email, category: category, message: message)
            isSubmitted = true
            email = ""
            message = ""
        } catch {
            self.error = error.localizedDescription
        }
        isSubmitting = false
    }

    public func reset() {
        isSubmitted = false
        error = nil
    }
}
