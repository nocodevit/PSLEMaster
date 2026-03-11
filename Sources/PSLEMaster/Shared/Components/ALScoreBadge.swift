import SwiftUI

public struct ALScoreBadge: View {
    let al: AchievementLevel

    public init(al: AchievementLevel) {
        self.al = al
    }

    public var body: some View {
        VStack(spacing: 4) {
            Text(al.displayName)
                .font(.title2.bold())
                .foregroundStyle(.white)
            Text(al.description)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(AppTheme.color(for: al))
        .clipShape(Capsule())
    }
}
