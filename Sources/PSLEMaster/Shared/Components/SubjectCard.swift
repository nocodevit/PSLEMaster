import SwiftUI

public struct SubjectCard: View {
    let subject: Subject
    let mastery: Double
    let action: () -> Void

    public init(subject: Subject, mastery: Double = 0, action: @escaping () -> Void) {
        self.subject = subject
        self.mastery = mastery
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: subject.icon)
                    .font(.system(size: 32))
                    .foregroundStyle(AppTheme.color(for: subject))

                Text(subject.rawValue)
                    .font(.headline)

                ProgressView(value: mastery)
                    .tint(AppTheme.color(for: subject))

                Text("\(Int(mastery * 100))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
