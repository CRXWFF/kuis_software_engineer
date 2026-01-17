import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quiz_result_model.dart';

class QuizHistoryService {
  static const String _historyKey = 'quiz_history';

  // Batasan maksimal hasil kuis yang disimpan
  static const int _maxResults = 50;

  // Batasan hari untuk menyimpan history
  static const int _maxDaysToKeep = 180;

  Future<List<QuizResultModel>> getQuizHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_historyKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((json) => QuizResultModel.fromJson(json)).toList();
    } catch (e) {
      // Jika data corrupt, clear storage
      await prefs.remove(_historyKey);
      return [];
    }
  }

  Future<void> saveQuizResult(QuizResultModel result) async {
    final prefs = await SharedPreferences.getInstance();
    var history = await getQuizHistory();

    // Tambahkan result baru di awal
    history.insert(0, result);

    // Auto-cleanup: Hapus data lebih dari _maxDaysToKeep
    final cutoffDate = DateTime.now().subtract(Duration(days: _maxDaysToKeep));
    history.removeWhere((r) => r.completedAt.isBefore(cutoffDate));

    // Batasi jumlah maksimal
    if (history.length > _maxResults) {
      history = history.sublist(0, _maxResults);
    }

    await _saveToPrefs(prefs, history);
  }

  Future<void> deleteQuizResult(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getQuizHistory();
    history.removeWhere((r) => r.id == id);

    await _saveToPrefs(prefs, history);
  }

  Future<void> _saveToPrefs(
    SharedPreferences prefs,
    List<QuizResultModel> history,
  ) async {
    if (history.isEmpty) {
      await prefs.remove(_historyKey);
    } else {
      final String data = json.encode(history.map((r) => r.toJson()).toList());
      await prefs.setString(_historyKey, data);
    }
  }

  // Method untuk mendapatkan history berdasarkan kategori
  Future<List<QuizResultModel>> getHistoryByCategory(String category) async {
    final history = await getQuizHistory();
    return history.where((r) => r.categoryName == category).toList();
  }

  // Method untuk mendapatkan statistik
  Future<Map<String, dynamic>> getStatistics() async {
    final history = await getQuizHistory();

    if (history.isEmpty) {
      return {
        'totalQuizzes': 0,
        'averageScore': 0.0,
        'totalPassed': 0,
        'totalFailed': 0,
        'bestScore': 0,
        'worstScore': 0,
      };
    }

    final totalPassed = history.where((r) => r.isPassed).length;
    final averageScore =
        history.map((r) => r.percentage).reduce((a, b) => a + b) /
        history.length;
    final bestScore = history
        .map((r) => r.percentage)
        .reduce((a, b) => a > b ? a : b);
    final worstScore = history
        .map((r) => r.percentage)
        .reduce((a, b) => a < b ? a : b);

    return {
      'totalQuizzes': history.length,
      'averageScore': averageScore,
      'totalPassed': totalPassed,
      'totalFailed': history.length - totalPassed,
      'bestScore': bestScore,
      'worstScore': worstScore,
    };
  }

  // Method untuk clear semua history
  Future<void> clearAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
