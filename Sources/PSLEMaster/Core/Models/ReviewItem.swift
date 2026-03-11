import Foundation

public struct ReviewItem: Identifiable, Codable, Sendable {
    public let id: UUID
    public let questionId: UUID
    public let userId: UUID
    public var nextReviewDate: Date
    public var interval: Int
    public var easeFactor: Double
    public var repetitions: Int
    public var lastReviewedAt: Date?

    public init(
        id: UUID = UUID(),
        questionId: UUID,
        userId: UUID,
        nextReviewDate: Date = Date(),
        interval: Int = 1,
        easeFactor: Double = 2.5,
        repetitions: Int = 0,
        lastReviewedAt: Date? = nil
    ) {
        self.id = id
        self.questionId = questionId
        self.userId = userId
        self.nextReviewDate = nextReviewDate
        self.interval = interval
        self.easeFactor = easeFactor
        self.repetitions = repetitions
        self.lastReviewedAt = lastReviewedAt
    }

    public mutating func updateAfterReview(quality: ReviewQuality) {
        let q = Double(quality.rawValue)
        let newEF = max(1.3, easeFactor + (0.1 - (5.0 - q) * (0.08 + (5.0 - q) * 0.02)))

        if quality.rawValue < 3 {
            repetitions = 0
            interval = 1
        } else {
            repetitions += 1
            switch repetitions {
            case 1: interval = 1
            case 2: interval = 6
            default: interval = Int(Double(interval) * newEF)
            }
        }

        easeFactor = newEF
        lastReviewedAt = Date()
        nextReviewDate = Calendar.current.date(byAdding: .day, value: interval, to: Date()) ?? Date()
    }
}

public enum ReviewQuality: Int, Codable, Sendable {
    case blackout = 0
    case incorrect = 1
    case almostCorrect = 2
    case correctDifficult = 3
    case correctHesitant = 4
    case perfect = 5
}
