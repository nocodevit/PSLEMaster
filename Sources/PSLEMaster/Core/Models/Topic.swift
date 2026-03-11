import Foundation

public struct Topic: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public let subject: Subject
    public let name: String
    public let description: String
    public let parentId: UUID?
    public let level: PrimaryLevel
    public let order: Int
    public var mastery: Double

    public init(
        id: UUID = UUID(),
        subject: Subject,
        name: String,
        description: String = "",
        parentId: UUID? = nil,
        level: PrimaryLevel,
        order: Int = 0,
        mastery: Double = 0
    ) {
        self.id = id
        self.subject = subject
        self.name = name
        self.description = description
        self.parentId = parentId
        self.level = level
        self.order = order
        self.mastery = mastery
    }

    public var masteryLevel: MasteryLevel {
        MasteryLevel(from: mastery)
    }
}

public enum PrimaryLevel: Int, CaseIterable, Codable, Sendable, Comparable {
    case p1 = 1, p2, p3, p4, p5, p6

    public var displayName: String { "P\(rawValue)" }

    public static func < (lhs: PrimaryLevel, rhs: PrimaryLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

public enum MasteryLevel: String, Codable, Sendable {
    case notStarted = "Not Started"
    case beginner = "Beginner"
    case developing = "Developing"
    case proficient = "Proficient"
    case mastered = "Mastered"

    public init(from score: Double) {
        switch score {
        case 0: self = .notStarted
        case 0..<0.3: self = .beginner
        case 0.3..<0.6: self = .developing
        case 0.6..<0.85: self = .proficient
        default: self = .mastered
        }
    }

    public var color: String {
        switch self {
        case .notStarted: return "gray"
        case .beginner: return "red"
        case .developing: return "orange"
        case .proficient: return "blue"
        case .mastered: return "green"
        }
    }
}
