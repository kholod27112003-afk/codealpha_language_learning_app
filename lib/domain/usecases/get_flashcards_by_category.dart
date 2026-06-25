import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/vocabulary_item.dart';
import '../repositories/language_repository.dart';

/// Use case: fetch vocabulary items filtered by category, used to
/// populate the flashcard practice flow.
class GetFlashcardsByCategory {
  final LanguageRepository repository;
  const GetFlashcardsByCategory(this.repository);

  Future<Either<Failure, List<VocabularyItem>>> call({
    required String languageCode,
    required String category,
  }) {
    if (category == 'All') {
      return repository.getAllVocabulary(languageCode);
    }
    return repository.getVocabularyByCategory(languageCode, category);
  }
}
