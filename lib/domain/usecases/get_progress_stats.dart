import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/quiz_result.dart';
import '../repositories/language_repository.dart';

/// Use case: fetch aggregate stats (words learned, quizzes taken,
/// average score, etc.) for the progress screen.
class GetProgressStats {
  final LanguageRepository repository;
  const GetProgressStats(this.repository);

  Future<Either<Failure, Map<String, int>>> getOverallStats(
    String languageCode,
  ) {
    return repository.getOverallStats(languageCode);
  }

  Future<Either<Failure, List<QuizResult>>> getQuizHistory(
    String languageCode,
  ) {
    return repository.getQuizResults(languageCode);
  }
}
