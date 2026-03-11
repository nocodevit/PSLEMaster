import XCTest
@testable import PSLEMaster

@MainActor
final class ViewModelTests: XCTestCase {

    // MARK: - OnboardingViewModel

    func testOnboardingValidation() {
        let vm = OnboardingViewModel()
        XCTAssertFalse(vm.isValid)

        vm.name = "Test"
        vm.email = "test@test.com"
        vm.password = "pass123"
        XCTAssertTrue(vm.isValid)
    }

    func testOnboardingToggleSubject() {
        let vm = OnboardingViewModel()
        XCTAssertEqual(vm.selectedSubjects.count, 3)

        vm.toggleSubject(.math)
        XCTAssertEqual(vm.selectedSubjects.count, 2)
        XCTAssertFalse(vm.selectedSubjects.contains(.math))

        vm.toggleSubject(.math)
        XCTAssertEqual(vm.selectedSubjects.count, 3)
        XCTAssertTrue(vm.selectedSubjects.contains(.math))
    }

    func testOnboardingCannotRemoveLastSubject() {
        let vm = OnboardingViewModel()
        vm.toggleSubject(.math)
        vm.toggleSubject(.science)
        XCTAssertEqual(vm.selectedSubjects.count, 1)

        vm.toggleSubject(.english)
        XCTAssertEqual(vm.selectedSubjects.count, 1) // cannot remove last
    }

    func testOnboardingSignUp() async {
        let vm = OnboardingViewModel()
        vm.name = "Test"
        vm.email = "test@test.com"
        vm.password = "pass123"

        await vm.signUp()
        XCTAssertTrue(vm.isComplete)
        XCTAssertNil(vm.error)
    }

    // MARK: - LearnViewModel

    func testLearnViewModelLoadTopics() {
        let vm = LearnViewModel()
        vm.loadTopics()
        XCTAssertFalse(vm.topics.isEmpty)
    }

    func testLearnViewModelProgress() {
        let vm = LearnViewModel()
        XCTAssertEqual(vm.progress, 0)
        XCTAssertFalse(vm.isComplete)
    }

    func testLearnViewModelStartPractice() async {
        let vm = LearnViewModel()
        await vm.startPractice(topicId: UUID())
        XCTAssertEqual(vm.currentQuestions.count, 10)
        XCTAssertEqual(vm.currentQuestionIndex, 0)
        XCTAssertNotNil(vm.currentQuestion)
    }

    func testLearnViewModelSubmitAndNext() async {
        let vm = LearnViewModel()
        await vm.startPractice(topicId: UUID())
        await vm.submitAnswer("A")
        XCTAssertNotNil(vm.answerResult)
        XCTAssertEqual(vm.totalAnswered, 1)

        vm.nextQuestion()
        XCTAssertEqual(vm.currentQuestionIndex, 1)
        XCTAssertNil(vm.selectedAnswer)
        XCTAssertNil(vm.answerResult)
    }

    // MARK: - ExamViewModel

    func testExamViewModelLoadTemplates() async {
        let vm = ExamViewModel()
        await vm.loadTemplates()
        XCTAssertEqual(vm.templates.count, 3)
    }

    func testExamViewModelStartExam() async {
        let vm = ExamViewModel()
        await vm.loadTemplates()
        guard let template = vm.templates.first else {
            XCTFail("No templates")
            return
        }
        await vm.startExam(template: template)
        XCTAssertNotNil(vm.currentSession)
        XCTAssertFalse(vm.questions.isEmpty)
    }

    func testExamViewModelAnswerAndSubmit() async {
        let vm = ExamViewModel()
        await vm.loadTemplates()
        guard let template = vm.templates.first else { return }
        await vm.startExam(template: template)

        for q in vm.questions {
            vm.answerQuestion(q.id, answer: "A")
        }
        XCTAssertEqual(vm.answers.count, vm.questions.count)

        await vm.submitExam()
        XCTAssertNotNil(vm.gradeResult)
        XCTAssertNotNil(vm.currentSession?.completedAt)
    }

    // MARK: - SupportViewModel

    func testSupportValidation() {
        let vm = SupportViewModel()
        XCTAssertFalse(vm.isValid)

        vm.email = "invalid"
        vm.message = "Help"
        XCTAssertFalse(vm.isValid)

        vm.email = "test@test.com"
        XCTAssertTrue(vm.isValid)
    }

    func testSupportSubmit() async {
        let vm = SupportViewModel()
        vm.email = "test@test.com"
        vm.message = "App crashed when I opened exam"
        vm.category = .bug

        await vm.submit()
        XCTAssertTrue(vm.isSubmitted)
        XCTAssertTrue(vm.email.isEmpty)
        XCTAssertTrue(vm.message.isEmpty)
    }

    func testSupportReset() async {
        let vm = SupportViewModel()
        vm.email = "test@test.com"
        vm.message = "Help"
        await vm.submit()
        XCTAssertTrue(vm.isSubmitted)

        vm.reset()
        XCTAssertFalse(vm.isSubmitted)
    }

    // MARK: - AchievementViewModel

    func testAchievementRankProgress() {
        let vm = AchievementViewModel()
        vm.xp = 1000
        vm.rank = .silver
        XCTAssertNotNil(vm.xpToNextRank)
        XCTAssertEqual(vm.xpToNextRank, 1000) // need 2000, have 1000
    }

    func testAchievementDiamondMaxRank() {
        let vm = AchievementViewModel()
        vm.rank = .diamond
        XCTAssertNil(vm.xpToNextRank)
        XCTAssertEqual(vm.rankProgress, 1.0)
    }
}
