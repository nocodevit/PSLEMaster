import Foundation

public enum AchievementLevel: Int, CaseIterable, Codable, Sendable, Comparable {
    case al1 = 1, al2, al3, al4, al5, al6, al7, al8

    public var displayName: String { "AL\(rawValue)" }

    public var markRange: ClosedRange<Int> {
        switch self {
        case .al1: return 90...100
        case .al2: return 85...89
        case .al3: return 80...84
        case .al4: return 75...79
        case .al5: return 65...74
        case .al6: return 45...64
        case .al7: return 20...44
        case .al8: return 0...19
        }
    }

    public var description: String {
        switch self {
        case .al1: return "Exceptional"
        case .al2: return "Excellent"
        case .al3: return "Very Good"
        case .al4: return "Good"
        case .al5: return "Above Average"
        case .al6: return "Average"
        case .al7: return "Below Average"
        case .al8: return "Needs Improvement"
        }
    }

    public static func from(percentage: Double) -> AchievementLevel {
        let mark = Int(percentage.rounded())
        for al in AchievementLevel.allCases {
            if al.markRange.contains(mark) {
                return al
            }
        }
        return .al8
    }

    public static func < (lhs: AchievementLevel, rhs: AchievementLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

public struct PSLEScore: Codable, Sendable, Equatable {
    public let subjectScores: [SubjectScore]

    public init(subjectScores: [SubjectScore]) {
        self.subjectScores = subjectScores
    }

    public var totalAL: Int {
        subjectScores.reduce(0) { $0 + $1.al.rawValue }
    }

    public var bestPossibleTotal: Int { 4 }
    public var worstPossibleTotal: Int { 32 }

    public var schoolBand: SchoolBand {
        SchoolBand.from(totalAL: totalAL)
    }
}

public struct SubjectScore: Codable, Sendable, Equatable {
    public let subject: Subject
    public let percentage: Double
    public let al: AchievementLevel

    public init(subject: Subject, percentage: Double) {
        self.subject = subject
        self.percentage = percentage
        self.al = AchievementLevel.from(percentage: percentage)
    }
}

public enum SchoolBand: String, Codable, Sendable {
    case posting1 = "Posting Group 1"
    case posting2 = "Posting Group 2"
    case posting3 = "Posting Group 3"

    public var alRange: String {
        switch self {
        case .posting1: return "AL 4-20"
        case .posting2: return "AL 21-24"
        case .posting3: return "AL 25-32"
        }
    }

    public static func from(totalAL: Int) -> SchoolBand {
        switch totalAL {
        case 4...20: return .posting1
        case 21...24: return .posting2
        default: return .posting3
        }
    }
}
