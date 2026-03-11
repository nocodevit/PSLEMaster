import Foundation

@MainActor
public final class DashboardViewModel: ObservableObject {
    @Published public var profile: UserProfile?
    @Published public var subjectStats: [SubjectStat] = []
    @Published public var recentExams: [ExamSession] = []
    @Published public var psleScore: PSLEScore?
    @Published public var weeklyXP: [DailyXP] = []
    @Published public var isLoading = false

    private let authService: AuthServiceProtocol
    private let examService: ExamServiceProtocol

    public init(
        authService: AuthServiceProtocol = MockAuthService(),
        examService: ExamServiceProtocol = MockExamService()
    ) {
        self.authService = authService
        self.examService = examService
    }

    public func loadDashboard() async {
        isLoading = true
        profile = await authService.currentUser()

        subjectStats = Subject.allCases.map { subject in
            SubjectStat(
                subject: subject,
                topicsMastered: Int.random(in: 5...30),
                totalTopics: subject.topicCount,
                averageScore: Double.random(in: 60...95),
                practiceCount: Int.random(in: 10...100),
                predictedAL: AchievementLevel.from(percentage: Double.random(in: 60...95))
            )
        }

        let scores = Subject.allCases.map { subject in
            SubjectScore(subject: subject, percentage: Double.random(in: 65...95))
        }
        psleScore = PSLEScore(subjectScores: scores)

        weeklyXP = (0..<7).map { i in
            let date = Calendar.current.date(byAdding: .day, value: -6 + i, to: Date()) ?? Date()
            return DailyXP(date: date, xp: Int.random(in: 20...150))
        }

        isLoading = false
    }
}

public struct SubjectStat: Identifiable, Sendable {
    public let id = UUID()
    public let subject: Subject
    public let topicsMastered: Int
    public let totalTopics: Int
    public let averageScore: Double
    public let practiceCount: Int
    public let predictedAL: AchievementLevel

    public var masteryPercentage: Double {
        guard totalTopics > 0 else { return 0 }
        return Double(topicsMastered) / Double(totalTopics)
    }
}

public struct DailyXP: Identifiable, Sendable {
    public let id = UUID()
    public let date: Date
    public let xp: Int

    public var dayLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}
