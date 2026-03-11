import Foundation

public protocol QuestionServiceProtocol: Sendable {
    func fetchQuestions(topicId: UUID, difficulty: Difficulty, limit: Int) async throws -> [Question]
    func fetchQuestions(subject: Subject, difficulty: Difficulty, limit: Int) async throws -> [Question]
    func submitAnswer(questionId: UUID, answer: String) async throws -> AnswerResult
}

public struct AnswerResult: Codable, Sendable {
    public let questionId: UUID
    public let isCorrect: Bool
    public let correctAnswer: String
    public let explanation: String
    public let xpEarned: Int

    public init(questionId: UUID, isCorrect: Bool, correctAnswer: String, explanation: String, xpEarned: Int) {
        self.questionId = questionId
        self.isCorrect = isCorrect
        self.correctAnswer = correctAnswer
        self.explanation = explanation
        self.xpEarned = xpEarned
    }
}

public final class MockQuestionService: QuestionServiceProtocol, @unchecked Sendable {
    public init() {}

    public func fetchQuestions(topicId: UUID, difficulty: Difficulty, limit: Int) async throws -> [Question] {
        SampleData.questions(for: .math, difficulty: difficulty, count: limit)
    }

    public func fetchQuestions(subject: Subject, difficulty: Difficulty, limit: Int) async throws -> [Question] {
        SampleData.questions(for: subject, difficulty: difficulty, count: limit)
    }

    public func submitAnswer(questionId: UUID, answer: String) async throws -> AnswerResult {
        AnswerResult(
            questionId: questionId,
            isCorrect: true,
            correctAnswer: answer,
            explanation: "Correct! Well done.",
            xpEarned: 10
        )
    }
}
