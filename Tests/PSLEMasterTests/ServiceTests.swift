import XCTest
@testable import PSLEMaster

final class ServiceTests: XCTestCase {

    // MARK: - MockAuthService

    func testAuthSignUpAndCurrentUser() async throws {
        let auth = MockAuthService()
        let beforeSignUp = await auth.currentUser()
        XCTAssertNil(beforeSignUp)

        let user = try await auth.signUp(email: "test@test.com", password: "pass123", name: "Test")
        XCTAssertEqual(user.email, "test@test.com")
        XCTAssertEqual(user.name, "Test")

        let current = await auth.currentUser()
        XCTAssertNotNil(current)
    }

    func testAuthSignOut() async throws {
        let auth = MockAuthService()
        _ = try await auth.signIn(email: "test@test.com", password: "pass")
        let afterSignIn = await auth.currentUser()
        XCTAssertNotNil(afterSignIn)

        try await auth.signOut()
        let afterSignOut = await auth.currentUser()
        XCTAssertNil(afterSignOut)
    }

    // MARK: - MockQuestionService

    func testQuestionServiceFetchByTopic() async throws {
        let service = MockQuestionService()
        let questions = try await service.fetchQuestions(topicId: UUID(), difficulty: .easy, limit: 5)
        XCTAssertEqual(questions.count, 5)
        XCTAssertEqual(questions.first?.difficulty, .easy)
    }

    func testQuestionServiceFetchBySubject() async throws {
        let service = MockQuestionService()
        let questions = try await service.fetchQuestions(subject: .science, difficulty: .hard, limit: 3)
        XCTAssertEqual(questions.count, 3)
        XCTAssertEqual(questions.first?.subject, .science)
    }

    // MARK: - MockExamService

    func testExamServiceFetchTemplates() async throws {
        let service = MockExamService()
        let templates = try await service.fetchTemplates(subject: .math)
        XCTAssertEqual(templates.count, 3) // easy, normal, hard
        XCTAssertTrue(templates.allSatisfy { $0.subject == .math })
    }

    func testExamServiceSubmitGradesExam() async throws {
        let service = MockExamService()
        let session = ExamSession(userId: UUID(), templateId: UUID(), subject: .math, difficulty: .normal, totalMarks: 100)
        let graded = try await service.submitExam(session: session)
        XCTAssertNotNil(graded.completedAt)
        XCTAssertNotNil(graded.score)
        XCTAssertNotNil(graded.alScore)
        XCTAssertNotNil(graded.feedback)
    }

    // MARK: - MockAIService

    func testAIServiceGradeExam() async throws {
        let service = MockAIService()
        let questions = SampleData.questions(for: .math, difficulty: .normal, count: 5)
        let answers = questions.map { ExamAnswer(questionId: $0.id, userAnswer: "A") }
        let result = try await service.gradeExam(answers: answers, questions: questions)
        XCTAssertEqual(result.gradedAnswers.count, answers.count)
        XCTAssertGreaterThan(result.totalScore, 0)
    }

    // MARK: - MockSupportService

    func testSupportServiceSubmitAndFetch() async throws {
        let service = MockSupportService()
        let ticket = try await service.submitTicket(email: "help@test.com", category: .bug, message: "App crashed")
        XCTAssertEqual(ticket.email, "help@test.com")
        XCTAssertEqual(ticket.category, .bug)
        XCTAssertEqual(ticket.status, .pending)

        let tickets = try await service.fetchTickets(userId: UUID())
        XCTAssertEqual(tickets.count, 1)
    }

    // MARK: - MockAchievementService

    func testAchievementServiceFetchBadges() async throws {
        let service = MockAchievementService()
        let badges = try await service.fetchBadges(userId: UUID())
        XCTAssertFalse(badges.isEmpty)
    }

    func testAchievementServiceUpdateStreak() async throws {
        let service = MockAchievementService()
        let streak = try await service.updateStreak(userId: UUID())
        XCTAssertGreaterThan(streak, 0)
    }
}
