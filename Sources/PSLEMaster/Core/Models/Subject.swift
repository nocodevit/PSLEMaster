import Foundation

public enum Subject: String, CaseIterable, Codable, Identifiable, Sendable {
    case math = "Mathematics"
    case science = "Science"
    case english = "English"

    public var id: String { rawValue }

    public var icon: String {
        switch self {
        case .math: return "function"
        case .science: return "flask"
        case .english: return "textformat.abc"
        }
    }

    public var color: String {
        switch self {
        case .math: return "blue"
        case .science: return "green"
        case .english: return "orange"
        }
    }

    public var topicCount: Int {
        switch self {
        case .math: return 65
        case .science: return 55
        case .english: return 50
        }
    }
}
