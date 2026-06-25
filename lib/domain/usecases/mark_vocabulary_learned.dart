import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../repositories/language_repository.dart';

/// Use case: toggle whether a vocabulary item has been learned,
/// which drives lesson progress calculations.
class MarkVocabularyLearned {
  final LanguageRepository repository;
  const MarkVocabularyLearned(this.repository);

  Future<Either<Failure, void>> call({
    required String vocabularyId,
    required bool isLearned,
  }) {
    return repository.markVocabularyLearned(vocabularyId, isLearned);
  }
}
