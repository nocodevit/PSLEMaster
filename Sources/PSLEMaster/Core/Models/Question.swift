import Foundation

public struct Question: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public let topicId: UUID
    public let subject: Subject
    public let type: QuestionType
    public let difficulty: Difficulty
    public let stem: String
    public let options: [String]?
    public let correctAnswer: String
    public let explanation: String
    public let imageURL: String?
    public let marks: Int

    public init(
        id: UUID = UUID(),
        topicId: UUID,
        subject: Subject,
        type: QuestionType,
        difficulty: Difficulty,
        stem: String,
        options: [String]? = nil,
        correctAnswer: String,
        explanation: String = "",
        imageURL: String? = nil,
        marks: Int = 1
    ) {
        self.id = id
        self.topicId = topicId
        self.subject = subject
        self.type = type
        self.difficulty = difficulty
        self.stem = stem
        self.options = options
        self.correctAnswer = correctAnswer
        self.explanation = explanation
        self.imageURL = imageURL
        self.marks = marks
    }
}

public enum QuestionType: String, Codable, Sendable {
    case multipleChoice = "MCQ"
    case openEnded = "Open-Ended"
    case fillInBlank = "Fill in the Blank"
    case trueOrFalse = "True or False"
    case shortAnswer = "Short Answer"
}

public enum Difficulty: String, CaseIterable, Codable, Sendable, Comparable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"

    public var multiplier: Double {
        switch self {
        case .easy: return 1.0
        case .normal: return 1.5
        case .hard: return 2.0
        }
    }

    public static func < (lhs: Difficulty, rhs: Difficulty) -> Bool {
        lhs.multiplier < rhs.multiplier
    }
}
