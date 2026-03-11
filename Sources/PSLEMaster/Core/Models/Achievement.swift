import Foundation

public struct UserProfile: Identifiable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var email: String
    public var level: PrimaryLevel
    public var subjects: [Subject]
    public var xp: Int
    public var streak: Int
    public var longestStreak: Int
    public var lastActiveDate: Date?
    public var badges: [Badge]
    public var createdAt: Date

    public init(
        id: UUID = UUID(),
        name: String,
        email: String,
        level: PrimaryLevel = .p6,
        subjects: [Subject] = Subject.allCases,
        xp: Int = 0,
        streak: Int = 0,
        longestStreak: Int = 0,
        lastActiveDate: Date? = nil,
        badges: [Badge] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.level = level
        self.subjects = subjects
        self.xp = xp
        self.streak = streak
        self.longestStreak = longestStreak
        self.lastActiveDate = lastActiveDate
        self.badges = badges
        self.createdAt = createdAt
    }

    public var rank: UserRank {
        UserRank.from(xp: xp)
    }
}

public struct Badge: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public let name: String
    public let description: String
    public let icon: String
    public let category: BadgeCategory
    public var earnedAt: Date?

    public init(
        id: UUID = UUID(),
        name: String,
        description: String,
        icon: String,
        category: BadgeCategory,
        earnedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.category = category
        self.earnedAt = earnedAt
    }

    public var isEarned: Bool { earnedAt != nil }
}

public enum BadgeCategory: String, Codable, Sendable {
    case streak = "Streak"
    case mastery = "Mastery"
    case exam = "Exam"
    case practice = "Practice"
    case special = "Special"
}

public enum UserRank: String, Codable, Sendable {
    case bronze = "Bronze"
    case silver = "Silver"
    case gold = "Gold"
    case platinum = "Platinum"
    case diamond = "Diamond"

    public var minXP: Int {
        switch self {
        case .bronze: return 0
        case .silver: return 500
        case .gold: return 2000
        case .platinum: return 5000
        case .diamond: return 10000
        }
    }

    public var icon: String {
        switch self {
        case .bronze: return "shield"
        case .silver: return "shield.fill"
        case .gold: return "crown"
        case .platinum: return "crown.fill"
        case .diamond: return "diamond"
        }
    }

    public static func from(xp: Int) -> UserRank {
        switch xp {
        case 10000...: return .diamond
        case 5000...: return .platinum
        case 2000...: return .gold
        case 500...: return .silver
        default: return .bronze
        }
    }

    public func xpToNext() -> Int? {
        switch self {
        case .bronze: return 500
        case .silver: return 2000
        case .gold: return 5000
        case .platinum: return 10000
        case .diamond: return nil
        }
    }
}

public struct XPEvent: Codable, Sendable {
    public let amount: Int
    public let reason: XPReason
    public let timestamp: Date

    public init(amount: Int, reason: XPReason, timestamp: Date = Date()) {
        self.amount = amount
        self.reason = reason
        self.timestamp = timestamp
    }
}

public enum XPReason: String, Codable, Sendable {
    case practiceComplete = "Practice Complete"
    case examComplete = "Exam Complete"
    case perfectScore = "Perfect Score"
    case dailyStreak = "Daily Streak"
    case topicMastered = "Topic Mastered"
    case badgeEarned = "Badge Earned"

    public var baseXP: Int {
        switch self {
        case .practiceComplete: return 10
        case .examComplete: return 50
        case .perfectScore: return 100
        case .dailyStreak: return 20
        case .topicMastered: return 75
        case .badgeEarned: return 30
        }
    }
}
