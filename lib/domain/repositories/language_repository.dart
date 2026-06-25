import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../entities/language.dart';
import '../entities/lesson.dart';
import '../entities/quiz_question.dart';
import '../entities/quiz_result.dart';
import '../entities/vocabulary_item.dart';

/// Domain-layer contract for all language learning data operations.
/// The data layer provides a concrete implementation of this interface,
/// keeping the domain layer independent of any persistence framework.
abstract class LanguageRepository {
  Future<Either<Failure, List<Language>>> getLanguages();

  Future<Either<Failure, List<Lesson>>> getLessons(String languageCode);

  Future<Either<Failure, List<VocabularyItem>>> getVocabularyForLesson(
    String lessonId,
  );

  Future<Either<Failure, List<VocabularyItem>>> getVocabularyByCategory(
    String languageCode,
    String category,
  );

  Future<Either<Failure, List<VocabularyItem>>> getAllVocabulary(
    String languageCode,
  );

  Future<Either<Failure, void>> markVocabularyLearned(
    String vocabularyId,
    bool isLearned,
  );

  Future<Either<Failure, List<QuizQuestion>>> getQuizQuestions(
    String languageCode,
    String category,
  );

  Future<Either<Failure, void>> saveQuizResult(QuizResult result);

  Future<Either<Failure, List<QuizResult>>> getQuizResults(
    String languageCode,
  );

  Future<Either<Failure, Map<String, int>>> getOverallStats(
    String languageCode,
  );
}
