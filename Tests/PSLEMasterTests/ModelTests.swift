import XCTest
@testable import PSLEMaster

final class ModelTests: XCTestCase {

    // MARK: - Subject

    func testSubjectAllCases() {
        XCTAssertEqual(Subject.allCases.count, 3)
        XCTAssertTrue(Subject.allCases.contains(.math))
        XCTAssertTrue(Subject.allCases.contains(.science))
        XCTAssertTrue(Subject.allCases.contains(.english))
    }

    func testSubjectCodable() throws {
        let data = try JSONEncoder().encode(Subject.math)
        let decoded = try JSONDecoder().decode(Subject.self, from: data)
        XCTAssertEqual(decoded, .math)
    }

    // MARK: - Topic

    func testTopicMasteryLevel() {
        let topic = Topic(subject: .math, name: "Fractions", level: .p5, mastery: 0.7)
        XCTAssertEqual(topic.masteryLevel, .proficient)

        let beginner = Topic(subject: .science, name: "Forces", level: .p6, mastery: 0.1)
        XCTAssertEqual(beginner.masteryLevel, .beginner)

        let mastered = Topic(subject: .english, name: "Grammar", level: .p4, mastery: 0.9)
        XCTAssertEqual(mastered.masteryLevel, .mastered)

        let notStarted = Topic(subject: .math, name: "Speed", level: .p6, mastery: 0)
        XCTAssertEqual(notStarted.masteryLevel, .notStarted)
    }

    func testPrimaryLevelComparable() {
        XCTAssertTrue(PrimaryLevel.p1 < PrimaryLevel.p6)
        XCTAssertTrue(PrimaryLevel.p3 < PrimaryLevel.p5)
    }

    // MARK: - Question

    func testDifficultyComparable() {
        XCTAssertTrue(Difficulty.easy < Difficulty.normal)
        XCTAssertTrue(Difficulty.normal < Difficulty.hard)
    }

    func testDifficultyMultiplier() {
        XCTAssertEqual(Difficulty.easy.multiplier, 1.0)
        XCTAssertEqual(Difficulty.normal.multiplier, 1.5)
        XCTAssertEqual(Difficulty.hard.multiplier, 2.0)
    }

    // MARK: - ExamSession

    func testExamSessionPercentage() {
        var session = ExamSession(userId: UUID(), templateId: UUID(), subject: .math, difficulty: .normal, totalMarks: 100)
        session.score = 85
        XCTAssertEqual(session.percentage, 85.0)
    }

    func testExamSessionPercentageZeroMarks() {
        let session = ExamSession(userId: UUID(), templateId: UUID(), subject: .math, difficulty: .normal, totalMarks: 0)
        XCTAssertEqual(session.percentage, 0)
    }

    func testExamSessionDuration() {
        let start = Date()
        let end = start.addingTimeInterval(3600)
        var session = ExamSession(userId: UUID(), templateId: UUID(), subject: .math, difficulty: .normal, startedAt: start, totalMarks: 100)
        XCTAssertNil(session.duration)
        session.completedAt = end
        XCTAssertEqual(session.duration!, 3600, accuracy: 0.1)
    }

    // MARK: - ExamSection

    func testExamSectionTotalMarks() {
        let section = ExamSection(name: "MCQ", questionType: .multipleChoice, questionCount: 15, marksPerQuestion: 2)
        XCTAssertEqual(section.totalMarks, 30)
    }

    // MARK: - Achievement

    func testUserRankFromXP() {
        XCTAssertEqual(UserRank.from(xp: 0), .bronze)
        XCTAssertEqual(UserRank.from(xp: 499), .bronze)
        XCTAssertEqual(UserRank.from(xp: 500), .silver)
        XCTAssertEqual(UserRank.from(xp: 1999), .silver)
        XCTAssertEqual(UserRank.from(xp: 2000), .gold)
        XCTAssertEqual(UserRank.from(xp: 4999), .gold)
        XCTAssertEqual(UserRank.from(xp: 5000), .platinum)
        XCTAssertEqual(UserRank.from(xp: 9999), .platinum)
        XCTAssertEqual(UserRank.from(xp: 10000), .diamond)
        XCTAssertEqual(UserRank.from(xp: 99999), .diamond)
    }

    func testUserRankXPToNext() {
        XCTAssertEqual(UserRank.bronze.xpToNext(), 500)
        XCTAssertEqual(UserRank.silver.xpToNext(), 2000)
        XCTAssertEqual(UserRank.gold.xpToNext(), 5000)
        XCTAssertEqual(UserRank.platinum.xpToNext(), 10000)
        XCTAssertNil(UserRank.diamond.xpToNext())
    }

    func testBadgeEarned() {
        let unearned = Badge(name: "Test", description: "Desc", icon: "star", category: .practice)
        XCTAssertFalse(unearned.isEarned)

        let earned = Badge(name: "Test", description: "Desc", icon: "star", category: .practice, earnedAt: Date())
        XCTAssertTrue(earned.isEarned)
    }

    func testXPReasonBaseXP() {
        XCTAssertEqual(XPReason.practiceComplete.baseXP, 10)
        XCTAssertEqual(XPReason.examComplete.baseXP, 50)
        XCTAssertEqual(XPReason.perfectScore.baseXP, 100)
    }

    // MARK: - SupportTicket

    func testSupportTicketDefaults() {
        let ticket = SupportTicket(email: "test@test.com", category: .bug, message: "Something broke")
        XCTAssertEqual(ticket.status, .pending)
        XCTAssertNil(ticket.aiDraft)
        XCTAssertNil(ticket.reply)
    }

    // MARK: - MasteryLevel

    func testMasteryLevelFromScore() {
        XCTAssertEqual(MasteryLevel(from: 0), .notStarted)
        XCTAssertEqual(MasteryLevel(from: 0.15), .beginner)
        XCTAssertEqual(MasteryLevel(from: 0.45), .developing)
        XCTAssertEqual(MasteryLevel(from: 0.7), .proficient)
        XCTAssertEqual(MasteryLevel(from: 0.9), .mastered)
        XCTAssertEqual(MasteryLevel(from: 1.0), .mastered)
    }
}
