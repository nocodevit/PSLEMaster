import Foundation

public protocol AchievementServiceProtocol: Sendable {
    func checkAndAward(userId: UUID, event: XPEvent) async throws -> [Badge]
    func fetchBadges(userId: UUID) async throws -> [Badge]
    func updateStreak(userId: UUID) async throws -> Int
}

public final class MockAchievementService: AchievementServiceProtocol, @unchecked Sendable {
    public init() {}

    public func checkAndAward(userId: UUID, event: XPEvent) async throws -> [Badge] {
        []
    }

    public func fetchBadges(userId: UUID) async throws -> [Badge] {
        SampleData.badges
    }

    public func updateStreak(userId: UUID) async throws -> Int {
        7
    }
}
