import SwiftUI

public struct ExamView: View {
    @StateObject private var vm = ExamViewModel()

    public init() {}

    public var body: some View {
        NavigationStack {
            Group {
                if vm.gradeResult != nil {
                    examResultView
                } else if !vm.questions.isEmpty {
                    examTakingView
                } else {
                    templateSelectionView
                }
            }
            .navigationTitle("Mock Exam")
        }
    }

    private var templateSelectionView: some View {
        VStack(spacing: 0) {
            Picker("Subject", selection: $vm.selectedSubject) {
                ForEach(Subject.allCases) { subject in
                    Text(subject.rawValue).tag(subject)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            .onChange(of: vm.selectedSubject) { _, _ in
                Task { await vm.loadTemplates() }
            }

            List(vm.templates) { template in
                Button {
                    Task { await vm.startExam(template: template) }
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(template.name)
                                .font(.headline)
                            Spacer()
                            DifficultyBadge(difficulty: template.difficulty)
                        }
                        HStack {
                            Label("\(template.totalMarks) marks", systemImage: "checkmark.circle")
                            Spacer()
                            Label("\(template.durationMinutes) min", systemImage: "clock")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .task { await vm.loadTemplates() }
    }

    private var examTakingView: some View {
        VStack {
            ProgressView(value: vm.progress)
                .padding(.horizontal)

            HStack {
                Text("\(vm.answers.count)/\(vm.questions.count) answered")
                Spacer()
                Image(systemName: "clock")
                Text(timeString(vm.timeRemaining))
            }
            .font(.caption)
            .padding(.horizontal)

            if let question = vm.currentQuestion {
                ScrollView {
                    QuestionView(
                        question: question,
                        selectedAnswer: vm.answers[question.id],
                        result: nil
                    ) { answer in
                        vm.answerQuestion(question.id, answer: answer)
                    }
                }
            }

            HStack {
                Button("Previous") { vm.currentIndex = max(0, vm.currentIndex - 1) }
                    .disabled(vm.currentIndex == 0)

                Spacer()

                if vm.currentIndex < vm.questions.count - 1 {
                    Button("Next") { vm.currentIndex += 1 }
                } else {
                    Button("Submit Exam") {
                        Task { await vm.submitExam() }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(vm.isGrading)
                }
            }
            .padding()
        }
    }

    private var examResultView: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let result = vm.gradeResult {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(AppTheme.color(for: result.al))

                    Text("Exam Complete")
                        .font(.title.bold())

                    ALScoreBadge(al: result.al)

                    HStack(spacing: 30) {
                        VStack {
                            Text("\(result.totalScore)")
                                .font(.title.bold())
                            Text("Score")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        VStack {
                            Text("\(result.totalMarks)")
                                .font(.title.bold())
                            Text("Total")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        VStack {
                            Text("\(Int(result.percentage))%")
                                .font(.title.bold())
                            Text("Percentage")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text(result.overallFeedback)
                        .padding()
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
    }

    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
