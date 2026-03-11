import Foundation

public protocol SupportServiceProtocol: Sendable {
    func submitTicket(email: String, category: TicketCategory, message: String) async throws -> SupportTicket
    func fetchTickets(userId: UUID) async throws -> [SupportTicket]
}

public final class MockSupportService: SupportServiceProtocol, @unchecked Sendable {
    private var tickets: [SupportTicket] = []

    public init() {}

    public func submitTicket(email: String, category: TicketCategory, message: String) async throws -> SupportTicket {
        let ticket = SupportTicket(email: email, category: category, message: message)
        tickets.append(ticket)
        return ticket
    }

    public func fetchTickets(userId: UUID) async throws -> [SupportTicket] {
        tickets
    }
}
