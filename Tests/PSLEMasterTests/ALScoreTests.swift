import XCTest
@testable import PSLEMaster

final class ALScoreTests: XCTestCase {
    func testALFromPercentage() {
        XCTAssertEqual(AchievementLevel.from(percentage: 95), .al1)
        XCTAssertEqual(AchievementLevel.from(percentage: 90), .al1)
        XCTAssertEqual(AchievementLevel.from(percentage: 87), .al2)
        XCTAssertEqual(AchievementLevel.from(percentage: 85), .al2)
        XCTAssertEqual(AchievementLevel.from(percentage: 82), .al3)
        XCTAssertEqual(AchievementLevel.from(percentage: 80), .al3)
        XCTAssertEqual(AchievementLevel.from(percentage: 77), .al4)
        XCTAssertEqual(AchievementLevel.from(percentage: 75), .al4)
        XCTAssertEqual(AchievementLevel.from(percentage: 70), .al5)
        XCTAssertEqual(AchievementLevel.from(percentage: 65), .al5)
        XCTAssertEqual(AchievementLevel.from(percentage: 50), .al6)
        XCTAssertEqual(AchievementLevel.from(percentage: 45), .al6)
        XCTAssertEqual(AchievementLevel.from(percentage: 30), .al7)
        XCTAssertEqual(AchievementLevel.from(percentage: 20), .al7)
        XCTAssertEqual(AchievementLevel.from(percentage: 15), .al8)
        XCTAssertEqual(AchievementLevel.from(percentage: 0), .al8)
    }

    func testALMarkRanges() {
        XCTAssertTrue(AchievementLevel.al1.markRange.contains(90))
        XCTAssertTrue(AchievementLevel.al1.markRange.contains(100))
        XCTAssertFalse(AchievementLevel.al1.markRange.contains(89))
        XCTAssertTrue(AchievementLevel.al8.markRange.contains(0))
        XCTAssertTrue(AchievementLevel.al8.markRange.contains(19))
        XCTAssertFalse(AchievementLevel.al8.markRange.contains(20))
    }

    func testALComparable() {
        XCTAssertTrue(AchievementLevel.al1 < AchievementLevel.al2)
        XCTAssertTrue(AchievementLevel.al1 < AchievementLevel.al8)
    }

    func testPSLEScoreTotal() {
        let scores = [
            SubjectScore(subject: .math, percentage: 92),
            SubjectScore(subject: .science, percentage: 88),
            SubjectScore(subject: .english, percentage: 76),
        ]
        let psle = PSLEScore(subjectScores: scores)

        XCTAssertEqual(scores[0].al, .al1)
        XCTAssertEqual(scores[1].al, .al2)
        XCTAssertEqual(scores[2].al, .al4)
        XCTAssertEqual(psle.totalAL, 7) // 1 + 2 + 4
    }

    func testSchoolBand() {
        XCTAssertEqual(SchoolBand.from(totalAL: 4), .posting1)
        XCTAssertEqual(SchoolBand.from(totalAL: 12), .posting1)
        XCTAssertEqual(SchoolBand.from(totalAL: 20), .posting1)
        XCTAssertEqual(SchoolBand.from(totalAL: 21), .posting2)
        XCTAssertEqual(SchoolBand.from(totalAL: 24), .posting2)
        XCTAssertEqual(SchoolBand.from(totalAL: 25), .posting3)
        XCTAssertEqual(SchoolBand.from(totalAL: 32), .posting3)
    }

    func testBestAndWorstPSLEScore() {
        let psle = PSLEScore(subjectScores: [])
        XCTAssertEqual(psle.bestPossibleTotal, 4)
        XCTAssertEqual(psle.worstPossibleTotal, 32)
    }
}
