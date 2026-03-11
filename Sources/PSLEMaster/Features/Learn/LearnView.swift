import SwiftUI

public struct LearnView: View {
    @StateObject private var vm = LearnViewModel()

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
                    practiceView
                }
            }
            .navigationTitle("Learn")
            .onAppear { vm.loadTopics() }
        }
    }

    private var topicList: some View {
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

    private var practiceView: some View {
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
                    Button("Next Question") {
                        vm.nextQuestion()
                    }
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
