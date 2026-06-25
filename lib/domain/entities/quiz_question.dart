import 'package:equatable/equatable.dart';

enum QuizQuestionType { multipleChoice, translation }

/// A single quiz/practice-test question (domain entity).
class QuizQuestion extends Equatable {
  final String id;
  final String languageCode;
  final String category;
  final QuizQuestionType type;
  final String questionText;
  final List<String> options; // for multiple choice
  final String correctAnswer;

  const QuizQuestion({
    required this.id,
    required this.languageCode,
    required this.category,
    required this.type,
    required this.questionText,
    required this.options,
    required this.correctAnswer,
  });

  @override
  List<Object?> get props =>
      [id, languageCode, category, type, questionText, options, correctAnswer];
}
