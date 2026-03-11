import SwiftUI

public enum AppTheme {
    public static let primaryColor = Color.blue
    public static let secondaryColor = Color.indigo
    public static let accentColor = Color.orange

    public static let mathColor = Color.blue
    public static let scienceColor = Color.green
    public static let englishColor = Color.orange

    public static func color(for subject: Subject) -> Color {
        switch subject {
        case .math: return mathColor
        case .science: return scienceColor
        case .english: return englishColor
        }
    }

    public static func color(for mastery: MasteryLevel) -> Color {
        switch mastery {
        case .notStarted: return .gray
        case .beginner: return .red
        case .developing: return .orange
        case .proficient: return .blue
        case .mastered: return .green
        }
    }

    public static func color(for al: AchievementLevel) -> Color {
        switch al {
        case .al1: return .green
        case .al2: return .mint
        case .al3: return .teal
        case .al4: return .blue
        case .al5: return .indigo
        case .al6: return .orange
        case .al7: return .red
        case .al8: return .gray
        }
    }

    public static func color(for rank: UserRank) -> Color {
        switch rank {
        case .bronze: return .brown
        case .silver: return .gray
        case .gold: return .yellow
        case .platinum: return .cyan
        case .diamond: return .purple
        }
    }
}
