import 'package:equatable/equatable.dart';

/// Stores the outcome of a completed quiz attempt (domain entity),
/// used to drive the progress/stats screen.
class QuizResult extends Equatable {
  final String id;
  final String languageCode;
  final String category;
  final int totalQuestions;
  final int correctAnswers;
  final DateTime takenAt;

  const QuizResult({
    required this.id,
    required this.languageCode,
    required this.category,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.takenAt,
  });

  double get scorePercent =>
      totalQuestions == 0 ? 0 : (correctAnswers / totalQuestions) * 100;

  @override
  List<Object?> get props =>
      [id, languageCode, category, totalQuestions, correctAnswers, takenAt];
}
