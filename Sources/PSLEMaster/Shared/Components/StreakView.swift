import SwiftUI

public struct StreakView: View {
    let streak: Int
    let xp: Int
    let rank: UserRank

    public init(streak: Int, xp: Int, rank: UserRank) {
        self.streak = streak
        self.xp = xp
        self.rank = rank
    }

    public var body: some View {
        HStack(spacing: 20) {
            statItem(icon: "flame.fill", value: "\(streak)", label: "Streak", color: .orange)
            Divider().frame(height: 30)
            statItem(icon: "star.fill", value: "\(xp)", label: "XP", color: .yellow)
            Divider().frame(height: 30)
            statItem(icon: rank.icon, value: rank.rawValue, label: "Rank", color: AppTheme.color(for: rank))
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func statItem(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(value)
                .font(.headline)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
