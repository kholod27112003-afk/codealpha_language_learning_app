import '../../domain/entities/quiz_question.dart';

/// Data-layer representation of [QuizQuestion], with (de)serialization
/// to/from the local SQLite database. Options are stored as a
/// delimiter-joined string since SQLite has no native array type.
class QuizQuestionModel extends QuizQuestion {
  const QuizQuestionModel({
    required super.id,
    required super.languageCode,
    required super.category,
    required super.type,
    required super.questionText,
    required super.options,
    required super.correctAnswer,
  });

  factory QuizQuestionModel.fromMap(Map<String, dynamic> map) {
    return QuizQuestionModel(
      id: map['id'] as String,
      languageCode: map['language_code'] as String,
      category: map['category'] as String,
      type: (map['type'] as String) == 'translation'
          ? QuizQuestionType.translation
          : QuizQuestionType.multipleChoice,
      questionText: map['question_text'] as String,
      options: (map['options'] as String).split('|||'),
      correctAnswer: map['correct_answer'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'language_code': languageCode,
      'category': category,
      'type': type == QuizQuestionType.translation ? 'translation' : 'multiple_choice',
      'question_text': questionText,
      'options': options.join('|||'),
      'correct_answer': correctAnswer,
    };
  }
}
