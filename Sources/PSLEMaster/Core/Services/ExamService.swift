import Foundation

public protocol ExamServiceProtocol: Sendable {
    func fetchTemplates(subject: Subject) async throws -> [ExamTemplate]
    func generateExam(templateId: UUID, difficulty: Difficulty) async throws -> ExamSession
    func submitExam(session: ExamSession) async throws -> ExamSession
    func fetchHistory(userId: UUID) async throws -> [ExamSession]
}

public final class MockExamService: ExamServiceProtocol, @unchecked Sendable {
    public init() {}

    public func fetchTemplates(subject: Subject) async throws -> [ExamTemplate] {
        SampleData.examTemplates(for: subject)
    }

    public func generateExam(templateId: UUID, difficulty: Difficulty) async throws -> ExamSession {
        ExamSession(
            userId: UUID(),
            templateId: templateId,
            subject: .math,
            difficulty: difficulty,
            totalMarks: 100
        )
    }

    public func submitExam(session: ExamSession) async throws -> ExamSession {
        var graded = session
        graded.completedAt = Date()
        graded.score = 85
        graded.alScore = .al2
        graded.feedback = "Great performance! Focus on word problems for improvement."
        return graded
    }

    public func fetchHistory(userId: UUID) async throws -> [ExamSession] {
        []
    }
}
