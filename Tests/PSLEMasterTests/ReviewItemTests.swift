import XCTest
@testable import PSLEMaster

final class ReviewItemTests: XCTestCase {

    func testSRSPerfectReview() {
        var item = ReviewItem(questionId: UUID(), userId: UUID())
        XCTAssertEqual(item.repetitions, 0)
        XCTAssertEqual(item.interval, 1)

        item.updateAfterReview(quality: .perfect)
        XCTAssertEqual(item.repetitions, 1)
        XCTAssertEqual(item.interval, 1)

        item.updateAfterReview(quality: .perfect)
        XCTAssertEqual(item.repetitions, 2)
        XCTAssertEqual(item.interval, 6)

        item.updateAfterReview(quality: .perfect)
        XCTAssertEqual(item.repetitions, 3)
        XCTAssertTrue(item.interval > 6)
    }

    func testSRSFailedReview() {
        var item = ReviewItem(questionId: UUID(), userId: UUID(), interval: 10, repetitions: 5)

        item.updateAfterReview(quality: .incorrect)
        XCTAssertEqual(item.repetitions, 0)
        XCTAssertEqual(item.interval, 1)
    }

    func testSRSEaseFactorNeverBelowMinimum() {
        var item = ReviewItem(questionId: UUID(), userId: UUID(), easeFactor: 1.3)

        for _ in 0..<10 {
            item.updateAfterReview(quality: .almostCorrect)
        }
        XCTAssertGreaterThanOrEqual(item.easeFactor, 1.3)
    }

    func testSRSNextReviewDateUpdated() {
        var item = ReviewItem(questionId: UUID(), userId: UUID())
        let before = Date()

        item.updateAfterReview(quality: .perfect)

        XCTAssertNotNil(item.lastReviewedAt)
        XCTAssertTrue(item.nextReviewDate >= before)
    }
}
