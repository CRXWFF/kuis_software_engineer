import 'package:get/get.dart';
import '../models/quiz_result_model.dart';
import '../services/quiz_history_service.dart';

class QuizHistoryController extends GetxController {
  final QuizHistoryService _historyService = QuizHistoryService();

  final RxList<QuizResultModel> quizHistory = <QuizResultModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString selectedCategory = 'All'.obs;
  final RxMap<String, dynamic> statistics = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
    loadStatistics();
  }

  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      final data = await _historyService.getQuizHistory();
      quizHistory.value = data;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load quiz history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStatistics() async {
    try {
      final stats = await _historyService.getStatistics();
      statistics.value = stats;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load statistics: $e');
    }
  }

  Future<void> saveQuizResult(QuizResultModel result) async {
    try {
      await _historyService.saveQuizResult(result);
      await loadHistory();
      await loadStatistics();
    } catch (e) {
      Get.snackbar('Error', 'Failed to save quiz result: $e');
    }
  }

  Future<void> deleteQuizResult(String id) async {
    try {
      await _historyService.deleteQuizResult(id);
      await loadHistory();
      await loadStatistics();
      Get.back();
      Get.snackbar('Success', 'Quiz result deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete quiz result: $e');
    }
  }

  Future<void> filterByCategory(String category) async {
    selectedCategory.value = category;
    if (category == 'All') {
      await loadHistory();
    } else {
      isLoading.value = true;
      try {
        final data = await _historyService.getHistoryByCategory(category);
        quizHistory.value = data;
      } catch (e) {
        Get.snackbar('Error', 'Failed to filter history: $e');
      } finally {
        isLoading.value = false;
      }
    }
  }

  Future<void> clearAllHistory() async {
    try {
      await _historyService.clearAllHistory();
      await loadHistory();
      await loadStatistics();
      Get.snackbar('Success', 'All quiz history cleared');
    } catch (e) {
      Get.snackbar('Error', 'Failed to clear history: $e');
    }
  }

  List<QuizResultModel> get filteredHistory {
    if (selectedCategory.value == 'All') {
      return quizHistory;
    }
    return quizHistory
        .where((r) => r.categoryName == selectedCategory.value)
        .toList();
  }

  List<String> get availableCategories {
    final categories = quizHistory.map((r) => r.categoryName).toSet().toList();
    categories.insert(0, 'All');
    return categories;
  }
}
