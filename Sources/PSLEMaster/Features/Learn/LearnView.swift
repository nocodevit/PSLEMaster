import SwiftUI

public struct LearnView: View {
    @StateObject private var vm = LearnViewModel()
    private let device = DeviceType.current

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Subject", selection: $vm.selectedSubject) {
                    ForEach(Subject.allCases) { subject in
                        Text(subject.rawValue).tag(subject)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                .onChange(of: vm.selectedSubject) { _, _ in vm.loadTopics() }

                if vm.currentQuestions.isEmpty {
                    topicList
                } else {
                    practiceContent
                }
            }
            .navigationTitle("Learn")
            .onAppear { vm.loadTopics() }
        }
    }

    private var topicList: some View {
        Group {
            switch device {
            case .pad: iPadTopicGrid
            case .phone: phoneTopicList
            }
        }
    }

    private var iPadTopicGrid: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(vm.topics) { topic in
                    Button {
                        Task { await vm.startPractice(topicId: topic.id) }
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: vm.selectedSubject.icon)
                                .font(.system(size: 28))
                                .foregroundStyle(AppTheme.color(for: vm.selectedSubject))

                            Text(topic.name)
                                .font(.headline)
                                .multilineTextAlignment(.center)

                            Text(topic.level.displayName)
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            ProgressView(value: topic.mastery)
                                .tint(AppTheme.color(for: topic.masteryLevel))

                            Text(topic.masteryLevel.rawValue)
                                .font(.caption2)
                                .foregroundStyle(AppTheme.color(for: topic.masteryLevel))
                        }
                        .padding()
                        .frame(maxWidth: .infinity, minHeight: 160)
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
    }

    private var phoneTopicList: some View {
        List(vm.topics) { topic in
            Button {
                Task { await vm.startPractice(topicId: topic.id) }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(topic.name)
                            .font(.headline)
                        Text(topic.level.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(topic.masteryLevel.rawValue)
                            .font(.caption)
                            .foregroundStyle(AppTheme.color(for: topic.masteryLevel))
                        ProgressView(value: topic.mastery)
                            .frame(width: 60)
                            .tint(AppTheme.color(for: topic.masteryLevel))
                    }
                }
            }
        }
    }

    private var practiceContent: some View {
        Group {
            switch device {
            case .pad: iPadPracticeView
            case .phone: phonePracticeView
            }
        }
    }

    // MARK: - iPad practice (split: question left, stats right)

    private var iPadPracticeView: some View {
        HStack(spacing: 0) {
            VStack {
                ProgressView(value: vm.progress)
                    .padding(.horizontal)

                if vm.isComplete {
                    practiceCompleteView
                } else if let question = vm.currentQuestion {
                    ScrollView {
                        QuestionView(
                            question: question,
                            selectedAnswer: vm.selectedAnswer,
                            result: vm.answerResult
                        ) { answer in
                            Task { await vm.submitAnswer(answer) }
                        }
                        .frame(maxWidth: 600)
                    }

                    if vm.answerResult != nil {
                        Button("Next Question") { vm.nextQuestion() }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .padding()
                    }
                }
            }
            .frame(maxWidth: .infinity)

            Divider()

            VStack(spacing: 20) {
                Text("Progress")
                    .font(.title3.bold())

                VStack(spacing: 8) {
                    statRow("Question", value: "\(vm.currentQuestionIndex + 1)/\(vm.currentQuestions.count)")
                    statRow("Score", value: "\(vm.score)/\(vm.totalAnswered)")
                    if vm.totalAnswered > 0 {
                        statRow("Accuracy", value: "\(Int(Double(vm.score) / Double(vm.totalAnswered) * 100))%")
                    }
                }

                Spacer()

                if vm.isComplete {
                    ALScoreBadge(al: AchievementLevel.from(
                        percentage: vm.totalAnswered > 0 ? Double(vm.score) / Double(vm.totalAnswered) * 100 : 0
                    ))
                }
            }
            .padding()
            .frame(width: 240)
        }
    }

    private func statRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.headline)
        }
    }

    // MARK: - iPhone practice (original)

    private var phonePracticeView: some View {
        VStack {
            ProgressView(value: vm.progress)
                .padding(.horizontal)

            HStack {
                Text("Score: \(vm.score)/\(vm.totalAnswered)")
                    .font(.headline)
                Spacer()
                Text("\(vm.currentQuestionIndex + 1)/\(vm.currentQuestions.count)")
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)

            if vm.isComplete {
                practiceCompleteView
            } else if let question = vm.currentQuestion {
                ScrollView {
                    QuestionView(
                        question: question,
                        selectedAnswer: vm.selectedAnswer,
                        result: vm.answerResult
                    ) { answer in
                        Task { await vm.submitAnswer(answer) }
                    }
                }

                if vm.answerResult != nil {
                    Button("Next Question") { vm.nextQuestion() }
                        .buttonStyle(.borderedProminent)
                        .padding()
                }
            }
        }
    }

    private var practiceCompleteView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 60))
                .foregroundStyle(.green)
            Text("Practice Complete!")
                .font(.title2.bold())
            Text("\(vm.score)/\(vm.totalAnswered) correct")
                .font(.title3)
            ALScoreBadge(al: AchievementLevel.from(
                percentage: vm.totalAnswered > 0 ? Double(vm.score) / Double(vm.totalAnswered) * 100 : 0
            ))
        }
        .padding()
    }
}
