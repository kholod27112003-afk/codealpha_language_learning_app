import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/lesson.dart';
import '../repositories/language_repository.dart';

/// Use case: fetch all lessons for a given language, including progress.
class GetLessons {
  final LanguageRepository repository;
  const GetLessons(this.repository);

  Future<Either<Failure, List<Lesson>>> call(String languageCode) {
    return repository.getLessons(languageCode);
  }
}
