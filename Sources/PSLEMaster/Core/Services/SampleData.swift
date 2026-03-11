import Foundation

public enum SampleData {
    public static func questions(for subject: Subject, difficulty: Difficulty, count: Int) -> [Question] {
        let topicId = UUID()
        return (0..<count).map { i in
            Question(
                topicId: topicId,
                subject: subject,
                type: .multipleChoice,
                difficulty: difficulty,
                stem: sampleStem(for: subject, index: i),
                options: ["A", "B", "C", "D"],
                correctAnswer: "A",
                explanation: "The correct answer is A.",
                marks: subject == .math ? 2 : 1
            )
        }
    }

    private static func sampleStem(for subject: Subject, index: Int) -> String {
        switch subject {
        case .math:
            let items = ["pens", "books", "erasers", "rulers", "notebooks"]
            let n = (index + 2) * 3
            let item = items[index % items.count]
            return "Tom bought \(n) \(item) at $2 each. How much did he pay in total?"
        case .science:
            let topics = ["photosynthesis", "water cycle", "magnets", "electrical circuits", "life cycles"]
            return "Which of the following best describes \(topics[index % topics.count])?"
        case .english:
            let words = ["beautiful", "enormous", "ancient", "fragile", "brilliant"]
            return "Choose the word that is closest in meaning to '\(words[index % words.count])'."
        }
    }

    public static func topics(for subject: Subject) -> [Topic] {
        let topicNames: [String]
        switch subject {
        case .math:
            topicNames = ["Whole Numbers", "Fractions", "Decimals", "Percentage", "Ratio",
                          "Speed", "Geometry", "Area & Perimeter", "Volume", "Algebra"]
        case .science:
            topicNames = ["Diversity of Living Things", "Cycles in Nature", "Energy",
                          "Forces", "Interactions within Environment", "Systems"]
        case .english:
            topicNames = ["Grammar", "Vocabulary", "Comprehension", "Synthesis & Transformation",
                          "Composition", "Editing", "Cloze Passage"]
        }
        return topicNames.enumerated().map { i, name in
            Topic(subject: subject, name: name, level: .p6, order: i)
        }
    }

    public static func examTemplates(for subject: Subject) -> [ExamTemplate] {
        Difficulty.allCases.map { diff in
            ExamTemplate(
                name: "\(subject.rawValue) Mock - \(diff.rawValue)",
                subject: subject,
                difficulty: diff,
                description: "Standard \(diff.rawValue) level mock exam",
                sections: [
                    ExamSection(name: "Section A - MCQ", questionType: .multipleChoice, questionCount: 15, marksPerQuestion: 2),
                    ExamSection(name: "Section B - Open-Ended", questionType: .openEnded, questionCount: 5, marksPerQuestion: 4),
                ],
                totalMarks: 50,
                durationMinutes: diff == .easy ? 45 : diff == .normal ? 60 : 75
            )
        }
    }

    public static var badges: [Badge] {
        [
            Badge(name: "First Steps", description: "Complete your first practice", icon: "star", category: .practice),
            Badge(name: "7-Day Streak", description: "Study 7 days in a row", icon: "flame", category: .streak),
            Badge(name: "Math Whiz", description: "Score AL1 in a Math mock exam", icon: "function", category: .exam),
            Badge(name: "Science Explorer", description: "Master 10 Science topics", icon: "flask", category: .mastery),
            Badge(name: "Word Smith", description: "Complete 100 English exercises", icon: "textformat", category: .practice),
            Badge(name: "Perfect Score", description: "Get 100% on any exam", icon: "trophy", category: .special),
        ]
    }
}
