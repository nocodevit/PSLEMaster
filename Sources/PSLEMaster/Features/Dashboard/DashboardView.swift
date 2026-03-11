import SwiftUI

public struct DashboardView: View {
    @StateObject private var vm = DashboardViewModel()
    private let device = DeviceType.current

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                switch device {
                case .pad: iPadDashboard
                case .phone: iPhoneDashboard
                }
            }
            .navigationTitle("Dashboard")
            .task { await vm.loadDashboard() }
        }
    }

    // MARK: - iPhone (single column)

    private var iPhoneDashboard: some View {
        VStack(spacing: 20) {
            if let profile = vm.profile {
                StreakView(streak: profile.streak, xp: profile.xp, rank: profile.rank)
            }
            if let psle = vm.psleScore {
                psleScoreCard(psle)
            }
            subjectStatsSection
            weeklyXPChart
        }
        .padding()
    }

    // MARK: - iPad (grid layout)

    private var iPadDashboard: some View {
        VStack(spacing: 24) {
            if let profile = vm.profile {
                StreakView(streak: profile.streak, xp: profile.xp, rank: profile.rank)
                    .padding(.horizontal)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                if let psle = vm.psleScore {
                    psleScoreCard(psle)
                }
                weeklyXPChart
            }
            .padding(.horizontal)

            subjectCardsGrid
                .padding(.horizontal)
        }
        .padding(.vertical)
    }

    private var subjectCardsGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Subject Progress")
                .font(.title3.bold())

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(vm.subjectStats) { stat in
                    subjectStatCard(stat)
                }
            }
        }
    }

    private func subjectStatCard(_ stat: SubjectStat) -> some View {
        VStack(spacing: 12) {
            Image(systemName: stat.subject.icon)
                .font(.system(size: 36))
                .foregroundStyle(AppTheme.color(for: stat.subject))

            Text(stat.subject.rawValue)
                .font(.headline)

            ProgressView(value: stat.masteryPercentage)
                .tint(AppTheme.color(for: stat.subject))

            HStack {
                Text(stat.predictedAL.displayName)
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.color(for: stat.predictedAL))
                Spacer()
                Text("\(stat.topicsMastered)/\(stat.totalTopics)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Text("\(Int(stat.averageScore))% avg")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Shared components

    private func psleScoreCard(_ score: PSLEScore) -> some View {
        VStack(spacing: 12) {
            Text("Predicted PSLE Score")
                .font(.headline)

            HStack(spacing: 16) {
                ForEach(score.subjectScores, id: \.subject) { ss in
                    VStack(spacing: 4) {
                        Image(systemName: ss.subject.icon)
                            .foregroundStyle(AppTheme.color(for: ss.subject))
                        ALScoreBadge(al: ss.al)
                        Text(ss.subject.rawValue)
                            .font(.caption2)
                    }
                }
            }

            Divider()

            HStack {
                VStack {
                    Text("Total AL")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(score.totalAL)")
                        .font(.title.bold())
                }
                Spacer()
                VStack {
                    Text("Posting Group")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(score.schoolBand.rawValue)
                        .font(.headline)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var subjectStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Subject Progress")
                .font(.headline)

            ForEach(vm.subjectStats) { stat in
                HStack {
                    Image(systemName: stat.subject.icon)
                        .foregroundStyle(AppTheme.color(for: stat.subject))
                        .frame(width: 30)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(stat.subject.rawValue)
                            .font(.subheadline.bold())
                        ProgressView(value: stat.masteryPercentage)
                            .tint(AppTheme.color(for: stat.subject))
                    }

                    VStack(alignment: .trailing) {
                        Text(stat.predictedAL.displayName)
                            .font(.caption.bold())
                            .foregroundStyle(AppTheme.color(for: stat.predictedAL))
                        Text("\(stat.topicsMastered)/\(stat.totalTopics)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var weeklyXPChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Activity")
                .font(.headline)

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(vm.weeklyXP) { daily in
                    VStack(spacing: 4) {
                        Text("\(daily.xp)")
                            .font(.caption2)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppTheme.primaryColor.opacity(0.7))
                            .frame(height: CGFloat(daily.xp) * 0.8)
                        Text(daily.dayLabel)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 140)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
