import 'package:get/get.dart';
import '../models/question_model.dart';
import '../services/api_service.dart';

class QuizController extends GetxController {
  final ApiService _apiService = ApiService();

  final RxList<QuestionModel> questions = <QuestionModel>[].obs;
  final RxInt currentQuestionIndex = 0.obs;
  final RxMap<int, String> userAnswers = <int, String>{}.obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxInt score = 0.obs;
  final RxBool quizCompleted = false.obs;

  Future<void> loadQuestions(String category) async {
    isLoading.value = true;
    error.value = '';
    questions.clear();
    currentQuestionIndex.value = 0;
    userAnswers.clear();
    score.value = 0;
    quizCompleted.value = false;

    try {
      final fetchedQuestions = await _apiService.fetchQuestions(category);
      questions.value = fetchedQuestions;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void selectAnswer(String answer) {
    userAnswers[currentQuestionIndex.value] = answer;
  }

  void nextQuestion() {
    if (currentQuestionIndex.value < questions.length - 1) {
      currentQuestionIndex.value++;
    }
  }

  void previousQuestion() {
    if (currentQuestionIndex.value > 0) {
      currentQuestionIndex.value--;
    }
  }

  void submitQuiz() {
    score.value = 0;
    for (int i = 0; i < questions.length; i++) {
      final userAnswer = userAnswers[i];
      if (userAnswer != null && questions[i].isCorrectAnswer(userAnswer)) {
        score.value++;
      }
    }
    quizCompleted.value = true;
  }

  String? getSelectedAnswer() {
    return userAnswers[currentQuestionIndex.value];
  }

  bool get isLastQuestion => currentQuestionIndex.value == questions.length - 1;
  bool get isFirstQuestion => currentQuestionIndex.value == 0;

  QuestionModel get currentQuestion => questions[currentQuestionIndex.value];
}
