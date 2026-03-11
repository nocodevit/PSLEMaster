import Foundation

@MainActor
public final class ExamViewModel: ObservableObject {
    @Published public var templates: [ExamTemplate] = []
    @Published public var currentSession: ExamSession?
    @Published public var questions: [Question] = []
    @Published public var currentIndex = 0
    @Published public var answers: [UUID: String] = [:]
    @Published public var gradeResult: GradeResult?
    @Published public var isLoading = false
    @Published public var isGrading = false
    @Published public var selectedSubject: Subject = .math
    @Published public var selectedDifficulty: Difficulty = .normal
    @Published public var timeRemaining: Int = 0
    @Published public var history: [ExamSession] = []

    private let examService: ExamServiceProtocol
    private let aiService: AIServiceProtocol
    private let questionService: QuestionServiceProtocol

    public init(
        examService: ExamServiceProtocol = MockExamService(),
        aiService: AIServiceProtocol = MockAIService(),
        questionService: QuestionServiceProtocol = MockQuestionService()
    ) {
        self.examService = examService
        self.aiService = aiService
        self.questionService = questionService
    }

    public func loadTemplates() async {
        isLoading = true
        do {
            templates = try await examService.fetchTemplates(subject: selectedSubject)
        } catch {}
        isLoading = false
    }

    public func startExam(template: ExamTemplate) async {
        isLoading = true
        currentIndex = 0
        answers = [:]
        gradeResult = nil
        do {
            currentSession = try await examService.generateExam(templateId: template.id, difficulty: template.difficulty)
            questions = try await aiService.generateVariant(template: template, difficulty: template.difficulty)
            timeRemaining = template.durationMinutes * 60
        } catch {}
        isLoading = false
    }

    public var currentQuestion: Question? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    public var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(answers.count) / Double(questions.count)
    }

    public func answerQuestion(_ questionId: UUID, answer: String) {
        answers[questionId] = answer
    }

    public func submitExam() async {
        guard var session = currentSession else { return }
        isGrading = true

        let examAnswers = answers.map { qId, ans in
            ExamAnswer(questionId: qId, userAnswer: ans)
        }

        do {
            let result = try await aiService.gradeExam(answers: examAnswers, questions: questions)
            gradeResult = result
            session.completedAt = Date()
            session.score = result.totalScore
            session.alScore = result.al
            session.feedback = result.overallFeedback
            currentSession = session
        } catch {}
        isGrading = false
    }

    public func loadHistory(userId: UUID) async {
        do {
            history = try await examService.fetchHistory(userId: userId)
        } catch {}
    }
}
