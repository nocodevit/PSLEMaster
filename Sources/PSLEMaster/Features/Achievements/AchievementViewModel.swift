import Foundation

@MainActor
public final class AchievementViewModel: ObservableObject {
    @Published public var badges: [Badge] = []
    @Published public var streak: Int = 0
    @Published public var xp: Int = 0
    @Published public var rank: UserRank = .bronze
    @Published public var isLoading = false

    private let achievementService: AchievementServiceProtocol

    public init(achievementService: AchievementServiceProtocol = MockAchievementService()) {
        self.achievementService = achievementService
    }

    public func loadAchievements(userId: UUID) async {
        isLoading = true
        do {
            badges = try await achievementService.fetchBadges(userId: userId)
            streak = try await achievementService.updateStreak(userId: userId)
        } catch {}
        isLoading = false
    }

    public var earnedBadges: [Badge] { badges.filter { $0.isEarned } }
    public var unearnedBadges: [Badge] { badges.filter { !$0.isEarned } }
    public var earnedCount: Int { earnedBadges.count }
    public var totalCount: Int { badges.count }

    public var xpToNextRank: Int? {
        guard let target = rank.xpToNext() else { return nil }
        return max(0, target - xp)
    }

    public var rankProgress: Double {
        guard let target = rank.xpToNext() else { return 1.0 }
        let base = rank.minXP
        guard target > base else { return 1.0 }
        return Double(xp - base) / Double(target - base)
    }
}
