import XCTest
@testable import PSLEMaster

final class SampleDataTests: XCTestCase {

    func testQuestionsGeneration() {
        for subject in Subject.allCases {
            let questions = SampleData.questions(for: subject, difficulty: .normal, count: 10)
            XCTAssertEqual(questions.count, 10)
            XCTAssertTrue(questions.allSatisfy { $0.subject == subject })
            XCTAssertTrue(questions.allSatisfy { $0.difficulty == .normal })
            XCTAssertTrue(questions.allSatisfy { $0.type == .multipleChoice })
            XCTAssertTrue(questions.allSatisfy { $0.options?.count == 4 })
        }
    }

    func testTopicsGeneration() {
        let mathTopics = SampleData.topics(for: .math)
        XCTAssertEqual(mathTopics.count, 10)
        XCTAssertTrue(mathTopics.allSatisfy { $0.subject == .math })

        let scienceTopics = SampleData.topics(for: .science)
        XCTAssertEqual(scienceTopics.count, 6)

        let englishTopics = SampleData.topics(for: .english)
        XCTAssertEqual(englishTopics.count, 7)
    }

    func testExamTemplatesGeneration() {
        for subject in Subject.allCases {
            let templates = SampleData.examTemplates(for: subject)
            XCTAssertEqual(templates.count, 3)
            XCTAssertTrue(templates.allSatisfy { $0.subject == subject })
            XCTAssertEqual(templates.map(\.difficulty), [.easy, .normal, .hard])
            XCTAssertTrue(templates.allSatisfy { !$0.sections.isEmpty })
        }
    }

    func testBadges() {
        let badges = SampleData.badges
        XCTAssertEqual(badges.count, 6)
        XCTAssertTrue(badges.allSatisfy { !$0.name.isEmpty })
        XCTAssertTrue(badges.allSatisfy { !$0.isEarned })
    }

    func testQuestionsHaveUniqueIds() {
        let questions = SampleData.questions(for: .math, difficulty: .easy, count: 20)
        let ids = Set(questions.map(\.id))
        XCTAssertEqual(ids.count, 20)
    }
}
