import Foundation

public protocol AIServiceProtocol: Sendable {
    func gradeExam(answers: [ExamAnswer], questions: [Question]) async throws -> GradeResult
    func generateVariant(template: ExamTemplate, difficulty: Difficulty) async throws -> [Question]
    func generateFeedback(session: ExamSession) async throws -> String
}

public struct GradeResult: Codable, Sendable {
    public let totalScore: Int
    public let totalMarks: Int
    public let gradedAnswers: [ExamAnswer]
    public let overallFeedback: String
    public let al: AchievementLevel

    public init(totalScore: Int, totalMarks: Int, gradedAnswers: [ExamAnswer], overallFeedback: String, al: AchievementLevel) {
        self.totalScore = totalScore
        self.totalMarks = totalMarks
        self.gradedAnswers = gradedAnswers
        self.overallFeedback = overallFeedback
        self.al = al
    }

    public var percentage: Double {
        guard totalMarks > 0 else { return 0 }
        return Double(totalScore) / Double(totalMarks) * 100
    }
}

public final class MockAIService: AIServiceProtocol, @unchecked Sendable {
    public init() {}

    public func gradeExam(answers: [ExamAnswer], questions: [Question]) async throws -> GradeResult {
        let score = answers.count * 8
        let total = questions.reduce(0) { $0 + $1.marks }
        let gradedAnswers = answers.map { answer in
            ExamAnswer(
                id: answer.id,
                questionId: answer.questionId,
                userAnswer: answer.userAnswer,
                isCorrect: true,
                marksAwarded: 8,
                aiFeedback: "Good answer."
            )
        }
        let percentage = total > 0 ? Double(score) / Double(total) * 100 : 0
        return GradeResult(
            totalScore: score,
            totalMarks: total,
            gradedAnswers: gradedAnswers,
            overallFeedback: "Well done! Keep practicing.",
            al: AchievementLevel.from(percentage: percentage)
        )
    }

    public func generateVariant(template: ExamTemplate, difficulty: Difficulty) async throws -> [Question] {
        SampleData.questions(for: template.subject, difficulty: difficulty, count: 10)
    }

    public func generateFeedback(session: ExamSession) async throws -> String {
        "You scored \(session.score ?? 0)/\(session.totalMarks). Focus on weaker topics to improve."
    }
}
