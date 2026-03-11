import Foundation

public struct ExamTemplate: Identifiable, Codable, Sendable {
    public let id: UUID
    public let name: String
    public let subject: Subject
    public let difficulty: Difficulty
    public let description: String
    public let sections: [ExamSection]
    public let totalMarks: Int
    public let durationMinutes: Int
    public let topicIds: [UUID]

    public init(
        id: UUID = UUID(),
        name: String,
        subject: Subject,
        difficulty: Difficulty,
        description: String = "",
        sections: [ExamSection],
        totalMarks: Int,
        durationMinutes: Int,
        topicIds: [UUID] = []
    ) {
        self.id = id
        self.name = name
        self.subject = subject
        self.difficulty = difficulty
        self.description = description
        self.sections = sections
        self.totalMarks = totalMarks
        self.durationMinutes = durationMinutes
        self.topicIds = topicIds
    }
}

public struct ExamSection: Identifiable, Codable, Sendable {
    public let id: UUID
    public let name: String
    public let questionType: QuestionType
    public let questionCount: Int
    public let marksPerQuestion: Int

    public init(
        id: UUID = UUID(),
        name: String,
        questionType: QuestionType,
        questionCount: Int,
        marksPerQuestion: Int
    ) {
        self.id = id
        self.name = name
        self.questionType = questionType
        self.questionCount = questionCount
        self.marksPerQuestion = marksPerQuestion
    }

    public var totalMarks: Int { questionCount * marksPerQuestion }
}

public struct ExamSession: Identifiable, Codable, Sendable {
    public let id: UUID
    public let userId: UUID
    public let templateId: UUID
    public let subject: Subject
    public let difficulty: Difficulty
    public let startedAt: Date
    public var completedAt: Date?
    public var answers: [ExamAnswer]
    public var score: Int?
    public var totalMarks: Int
    public var feedback: String?
    public var alScore: AchievementLevel?

    public init(
        id: UUID = UUID(),
        userId: UUID,
        templateId: UUID,
        subject: Subject,
        difficulty: Difficulty,
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        answers: [ExamAnswer] = [],
        score: Int? = nil,
        totalMarks: Int,
        feedback: String? = nil,
        alScore: AchievementLevel? = nil
    ) {
        self.id = id
        self.userId = userId
        self.templateId = templateId
        self.subject = subject
        self.difficulty = difficulty
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.answers = answers
        self.score = score
        self.totalMarks = totalMarks
        self.feedback = feedback
        self.alScore = alScore
    }

    public var percentage: Double {
        guard let score = score, totalMarks > 0 else { return 0 }
        return Double(score) / Double(totalMarks) * 100
    }

    public var duration: TimeInterval? {
        guard let completedAt = completedAt else { return nil }
        return completedAt.timeIntervalSince(startedAt)
    }
}

public struct ExamAnswer: Identifiable, Codable, Sendable {
    public let id: UUID
    public let questionId: UUID
    public var userAnswer: String
    public var isCorrect: Bool?
    public var marksAwarded: Int?
    public var aiFeedback: String?

    public init(
        id: UUID = UUID(),
        questionId: UUID,
        userAnswer: String,
        isCorrect: Bool? = nil,
        marksAwarded: Int? = nil,
        aiFeedback: String? = nil
    ) {
        self.id = id
        self.questionId = questionId
        self.userAnswer = userAnswer
        self.isCorrect = isCorrect
        self.marksAwarded = marksAwarded
        self.aiFeedback = aiFeedback
    }
}
