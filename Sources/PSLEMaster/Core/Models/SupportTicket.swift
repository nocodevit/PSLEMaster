import Foundation

public struct SupportTicket: Identifiable, Codable, Sendable {
    public let id: UUID
    public let userId: UUID?
    public let email: String
    public let category: TicketCategory
    public let message: String
    public var status: TicketStatus
    public var aiDraft: String?
    public var reply: String?
    public let createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        userId: UUID? = nil,
        email: String,
        category: TicketCategory,
        message: String,
        status: TicketStatus = .pending,
        aiDraft: String? = nil,
        reply: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.userId = userId
        self.email = email
        self.category = category
        self.message = message
        self.status = status
        self.aiDraft = aiDraft
        self.reply = reply
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public enum TicketCategory: String, CaseIterable, Codable, Sendable {
    case bug = "Bug Report"
    case question = "Question"
    case feedback = "Feedback"
    case billing = "Billing"
    case feature = "Feature Request"
}

public enum TicketStatus: String, Codable, Sendable {
    case pending
    case aiDrafted = "ai_drafted"
    case replied
    case closed
}
