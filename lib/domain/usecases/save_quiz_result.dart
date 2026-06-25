import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/quiz_result.dart';
import '../repositories/language_repository.dart';

/// Use case: persist the outcome of a completed quiz attempt
/// so it can feed into the progress/stats screen.
class SaveQuizResult {
  final LanguageRepository repository;
  const SaveQuizResult(this.repository);

  Future<Either<Failure, void>> call(QuizResult result) {
    return repository.saveQuizResult(result);
  }
}
