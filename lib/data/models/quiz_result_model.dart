import '../../domain/entities/quiz_result.dart';

/// Data-layer representation of [QuizResult], with (de)serialization
/// to/from the local SQLite database.
class QuizResultModel extends QuizResult {
  const QuizResultModel({
    required super.id,
    required super.languageCode,
    required super.category,
    required super.totalQuestions,
    required super.correctAnswers,
    required super.takenAt,
  });

  factory QuizResultModel.fromMap(Map<String, dynamic> map) {
    return QuizResultModel(
      id: map['id'] as String,
      languageCode: map['language_code'] as String,
      category: map['category'] as String,
      totalQuestions: map['total_questions'] as int,
      correctAnswers: map['correct_answers'] as int,
      takenAt: DateTime.fromMillisecondsSinceEpoch(map['taken_at'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'language_code': languageCode,
      'category': category,
      'total_questions': totalQuestions,
      'correct_answers': correctAnswers,
      'taken_at': takenAt.millisecondsSinceEpoch,
    };
  }

  factory QuizResultModel.fromEntity(QuizResult result) {
    return QuizResultModel(
      id: result.id,
      languageCode: result.languageCode,
      category: result.category,
      totalQuestions: result.totalQuestions,
      correctAnswers: result.correctAnswers,
      takenAt: result.takenAt,
    );
  }
}
