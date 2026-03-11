import SwiftUI

public struct AchievementView: View {
    @StateObject private var vm = AchievementViewModel()
    private let device = DeviceType.current

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    StreakView(streak: vm.streak, xp: vm.xp, rank: vm.rank)

                    rankProgressSection

                    badgesSection("Earned", badges: vm.earnedBadges, earned: true)
                    badgesSection("Locked", badges: vm.unearnedBadges, earned: false)
                }
                .padding()
            }
            .navigationTitle("Achievements")
            .task {
                await vm.loadAchievements(userId: UUID())
            }
        }
    }

    private var rankProgressSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text(vm.rank.rawValue)
                    .font(.headline)
                Spacer()
                if let next = vm.xpToNextRank {
                    Text("\(next) XP to next rank")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Max Rank!")
                        .font(.caption.bold())
                        .foregroundStyle(.purple)
                }
            }
            ProgressView(value: vm.rankProgress)
                .tint(AppTheme.color(for: vm.rank))
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func badgesSection(_ title: String, badges: [Badge], earned: Bool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(title) (\(badges.count))")
                .font(.headline)

            let minSize: CGFloat = device == .pad ? 140 : 100
            LazyVGrid(columns: [GridItem(.adaptive(minimum: minSize))], spacing: 16) {
                ForEach(badges) { badge in
                    VStack(spacing: 8) {
                        Image(systemName: badge.icon)
                            .font(.system(size: device == .pad ? 40 : 30))
                            .foregroundStyle(earned ? .yellow : .gray)
                        Text(badge.name)
                            .font(device == .pad ? .body.bold() : .caption.bold())
                            .multilineTextAlignment(.center)
                        Text(badge.description)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .opacity(earned ? 1 : 0.6)
                }
            }
        }
    }
}
