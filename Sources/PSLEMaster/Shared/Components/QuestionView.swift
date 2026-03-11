import SwiftUI

public struct QuestionView: View {
    let question: Question
    let selectedAnswer: String?
    let result: AnswerResult?
    let onSelect: (String) -> Void

    public init(question: Question, selectedAnswer: String?, result: AnswerResult?, onSelect: @escaping (String) -> Void) {
        self.question = question
        self.selectedAnswer = selectedAnswer
        self.result = result
        self.onSelect = onSelect
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                DifficultyBadge(difficulty: question.difficulty)
                Spacer()
                Text("\(question.marks) mark\(question.marks > 1 ? "s" : "")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(question.stem)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

            if let options = question.options {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    OptionRow(
                        label: ["A", "B", "C", "D"][index],
                        text: option,
                        isSelected: selectedAnswer == option,
                        isCorrect: result.map { $0.correctAnswer == option },
                        isRevealed: result != nil
                    ) {
                        if result == nil {
                            onSelect(option)
                        }
                    }
                }
            }

            if let result = result {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: result.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(result.isCorrect ? .green : .red)
                        Text(result.isCorrect ? "Correct!" : "Incorrect")
                            .font(.headline)
                            .foregroundStyle(result.isCorrect ? .green : .red)
                        Spacer()
                        Text("+\(result.xpEarned) XP")
                            .font(.caption.bold())
                            .foregroundStyle(.orange)
                    }
                    Text(result.explanation)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(result.isCorrect ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
    }
}

struct OptionRow: View {
    let label: String
    let text: String
    let isSelected: Bool
    let isCorrect: Bool?
    let isRevealed: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(.headline)
                    .frame(width: 32, height: 32)
                    .background(backgroundColor)
                    .foregroundStyle(.white)
                    .clipShape(Circle())

                Text(text)
                    .font(.body)
                    .foregroundStyle(.primary)

                Spacer()

                if isRevealed {
                    if isCorrect == true {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else if isSelected {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.red)
                    }
                }
            }
            .padding(12)
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .disabled(isRevealed)
    }

    private var backgroundColor: Color {
        if isRevealed {
            if isCorrect == true { return .green }
            if isSelected { return .red }
        }
        return isSelected ? .accentColor : .gray
    }
}

struct DifficultyBadge: View {
    let difficulty: Difficulty

    var body: some View {
        Text(difficulty.rawValue)
            .font(.caption.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    private var color: Color {
        switch difficulty {
        case .easy: return .green
        case .normal: return .orange
        case .hard: return .red
        }
    }
}
