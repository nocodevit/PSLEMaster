import Foundation

@MainActor
public final class LearnViewModel: ObservableObject {
    @Published public var topics: [Topic] = []
    @Published public var currentQuestions: [Question] = []
    @Published public var currentQuestionIndex = 0
    @Published public var selectedAnswer: String?
    @Published public var answerResult: AnswerResult?
    @Published public var isLoading = false
    @Published public var selectedSubject: Subject = .math
    @Published public var score = 0
    @Published public var totalAnswered = 0

    private let questionService: QuestionServiceProtocol

    public init(questionService: QuestionServiceProtocol = MockQuestionService()) {
        self.questionService = questionService
    }

    public func loadTopics() {
        topics = SampleData.topics(for: selectedSubject)
    }

    public func startPractice(topicId: UUID, difficulty: Difficulty = .normal) async {
        isLoading = true
        currentQuestionIndex = 0
        score = 0
        totalAnswered = 0
        selectedAnswer = nil
        answerResult = nil
        do {
            currentQuestions = try await questionService.fetchQuestions(topicId: topicId, difficulty: difficulty, limit: 10)
        } catch {}
        isLoading = false
    }

    public var currentQuestion: Question? {
        guard currentQuestionIndex < currentQuestions.count else { return nil }
        return currentQuestions[currentQuestionIndex]
    }

    public var progress: Double {
        guard !currentQuestions.isEmpty else { return 0 }
        return Double(currentQuestionIndex) / Double(currentQuestions.count)
    }

    public var isComplete: Bool {
        !currentQuestions.isEmpty && currentQuestionIndex >= currentQuestions.count
    }

    public func submitAnswer(_ answer: String) async {
        guard let question = currentQuestion else { return }
        selectedAnswer = answer
        do {
            let result = try await questionService.submitAnswer(questionId: question.id, answer: answer)
            answerResult = result
            if result.isCorrect { score += 1 }
            totalAnswered += 1
        } catch {}
    }

    public func nextQuestion() {
        currentQuestionIndex += 1
        selectedAnswer = nil
        answerResult = nil
    }
}
