import SwiftUI

public struct ExamView: View {
    @StateObject private var vm = ExamViewModel()
    private let device = DeviceType.current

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

    // MARK: - Template Selection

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

            switch device {
            case .pad: iPadTemplateGrid
            case .phone: phoneTemplateList
            }
        }
        .task { await vm.loadTemplates() }
    }

    private var iPadTemplateGrid: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(vm.templates) { template in
                    Button {
                        Task { await vm.startExam(template: template) }
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(AppTheme.color(for: template.subject))

                            Text(template.name)
                                .font(.headline)
                                .multilineTextAlignment(.center)

                            DifficultyBadge(difficulty: template.difficulty)

                            HStack {
                                Label("\(template.totalMarks)", systemImage: "checkmark.circle")
                                Label("\(template.durationMinutes)m", systemImage: "clock")
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, minHeight: 180)
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
    }

    private var phoneTemplateList: some View {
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

    // MARK: - Exam Taking

    private var examTakingView: some View {
        Group {
            switch device {
            case .pad: iPadExamView
            case .phone: phoneExamView
            }
        }
    }

    private var iPadExamView: some View {
        HStack(spacing: 0) {
            // Left: question navigator
            VStack {
                Text("Questions")
                    .font(.headline)
                    .padding(.top)

                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(44)), count: 5), spacing: 8) {
                        ForEach(0..<vm.questions.count, id: \.self) { i in
                            Button {
                                vm.currentIndex = i
                            } label: {
                                Text("\(i + 1)")
                                    .font(.caption.bold())
                                    .frame(width: 40, height: 40)
                                    .background(questionButtonColor(i))
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                    .padding()
                }

                VStack(spacing: 8) {
                    Text("\(vm.answers.count)/\(vm.questions.count) answered")
                        .font(.caption)
                    HStack {
                        Image(systemName: "clock")
                        Text(timeString(vm.timeRemaining))
                    }
                    .font(.headline)
                }
                .padding()

                Button("Submit Exam") {
                    Task { await vm.submitExam() }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(vm.isGrading)
                .padding()
            }
            .frame(width: 260)
            .background(.regularMaterial)

            Divider()

            // Right: current question
            VStack {
                ProgressView(value: vm.progress)
                    .padding()

                if let question = vm.currentQuestion {
                    ScrollView {
                        QuestionView(
                            question: question,
                            selectedAnswer: vm.answers[question.id],
                            result: nil
                        ) { answer in
                            vm.answerQuestion(question.id, answer: answer)
                        }
                        .frame(maxWidth: 700)
                        .padding(.horizontal)
                    }
                }

                HStack {
                    Button("Previous") { vm.currentIndex = max(0, vm.currentIndex - 1) }
                        .disabled(vm.currentIndex == 0)
                    Spacer()
                    Button("Next") { vm.currentIndex = min(vm.questions.count - 1, vm.currentIndex + 1) }
                        .disabled(vm.currentIndex >= vm.questions.count - 1)
                }
                .padding()
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func questionButtonColor(_ index: Int) -> Color {
        if index == vm.currentIndex { return .accentColor }
        if let q = vm.questions[safe: index], vm.answers[q.id] != nil { return .green }
        return .gray
    }

    private var phoneExamView: some View {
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

    // MARK: - Results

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

                    let columns = device == .pad
                        ? [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
                        : [GridItem(.flexible())]

                    LazyVGrid(columns: columns, spacing: 16) {
                        resultStat("Score", value: "\(result.totalScore)")
                        resultStat("Total", value: "\(result.totalMarks)")
                        resultStat("Percentage", value: "\(Int(result.percentage))%")
                    }

                    Text(result.overallFeedback)
                        .padding()
                        .frame(maxWidth: device == .pad ? 600 : .infinity)
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
    }

    private func resultStat(_ label: String, value: String) -> some View {
        VStack {
            Text(value)
                .font(.title.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
