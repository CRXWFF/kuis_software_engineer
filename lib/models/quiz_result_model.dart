class QuizResultModel {
  final String id;
  final String categoryName;
  final int score;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final DateTime completedAt;
  final double percentage;

  QuizResultModel({
    required this.id,
    required this.categoryName,
    required this.score,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.completedAt,
  }) : percentage = (score / totalQuestions * 100);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryName': categoryName,
      'score': score,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'wrongAnswers': wrongAnswers,
      'completedAt': completedAt.toIso8601String(),
      'percentage': percentage,
    };
  }

  factory QuizResultModel.fromJson(Map<String, dynamic> json) {
    return QuizResultModel(
      id: json['id'] ?? '',
      categoryName: json['categoryName'] ?? '',
      score: json['score'] ?? 0,
      totalQuestions: json['totalQuestions'] ?? 0,
      correctAnswers: json['correctAnswers'] ?? 0,
      wrongAnswers: json['wrongAnswers'] ?? 0,
      completedAt: DateTime.parse(json['completedAt']),
    );
  }

  bool get isPassed => percentage >= 60;

  String get grade {
    if (percentage >= 90) return 'A';
    if (percentage >= 80) return 'B';
    if (percentage >= 70) return 'C';
    if (percentage >= 60) return 'D';
    return 'E';
  }
}
