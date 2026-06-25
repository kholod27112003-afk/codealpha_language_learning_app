import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/quiz_question.dart';
import '../repositories/language_repository.dart';

/// Use case: fetch quiz questions for a given language + category
/// to start a practice test session.
class GetQuizQuestions {
  final LanguageRepository repository;
  const GetQuizQuestions(this.repository);

  Future<Either<Failure, List<QuizQuestion>>> call({
    required String languageCode,
    required String category,
  }) {
    return repository.getQuizQuestions(languageCode, category);
  }
}
