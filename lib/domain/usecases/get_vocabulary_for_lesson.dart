import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/vocabulary_item.dart';
import '../repositories/language_repository.dart';

/// Use case: fetch the vocabulary items that belong to a specific lesson.
class GetVocabularyForLesson {
  final LanguageRepository repository;
  const GetVocabularyForLesson(this.repository);

  Future<Either<Failure, List<VocabularyItem>>> call(String lessonId) {
    return repository.getVocabularyForLesson(lessonId);
  }
}
