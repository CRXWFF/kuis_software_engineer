class QuestionModel {
  final int id;
  final String question;
  final String? description;
  final Map<String, String?> answers;
  final Map<String, String> correctAnswers;
  final String? explanation;
  final String category;
  final String difficulty;

  QuestionModel({
    required this.id,
    required this.question,
    this.description,
    required this.answers,
    required this.correctAnswers,
    this.explanation,
    required this.category,
    required this.difficulty,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] ?? 0,
      question: json['question'] ?? '',
      description: json['description'],
      answers: {
        'answer_a': json['answers']['answer_a'],
        'answer_b': json['answers']['answer_b'],
        'answer_c': json['answers']['answer_c'],
        'answer_d': json['answers']['answer_d'],
        'answer_e': json['answers']['answer_e'],
        'answer_f': json['answers']['answer_f'],
      },
      correctAnswers: {
        'answer_a_correct':
            json['correct_answers']['answer_a_correct'] ?? 'false',
        'answer_b_correct':
            json['correct_answers']['answer_b_correct'] ?? 'false',
        'answer_c_correct':
            json['correct_answers']['answer_c_correct'] ?? 'false',
        'answer_d_correct':
            json['correct_answers']['answer_d_correct'] ?? 'false',
        'answer_e_correct':
            json['correct_answers']['answer_e_correct'] ?? 'false',
        'answer_f_correct':
            json['correct_answers']['answer_f_correct'] ?? 'false',
      },
      explanation: json['explanation'],
      category: json['category'] ?? '',
      difficulty: json['difficulty'] ?? '',
    );
  }

  List<String> getAnswerOptions() {
    return answers.entries
        .where((entry) => entry.value != null && entry.value!.isNotEmpty)
        .map((entry) => entry.key)
        .toList();
  }

  bool isCorrectAnswer(String answerKey) {
    return correctAnswers['${answerKey}_correct'] == 'true';
  }
}
