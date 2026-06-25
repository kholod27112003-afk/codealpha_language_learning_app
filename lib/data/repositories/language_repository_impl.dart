import 'package:dartz/dartz.dart';

import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/language.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/vocabulary_item.dart';
import '../../domain/repositories/language_repository.dart';
import '../datasources/local/language_local_data_source.dart';
import '../models/quiz_result_model.dart';

/// Concrete implementation of [LanguageRepository].
///
/// Currently backed entirely by [LanguageLocalDataSource] (SQLite),
/// which keeps the app fully functional offline. To sync with a
/// remote backend such as Firebase, introduce a `LanguageRemoteDataSource`
/// with the same method signatures and merge/sync its results here
/// (e.g. fetch remote -> upsert into local datasource -> read from local)
/// without touching the domain layer or any UI code.
class LanguageRepositoryImpl implements LanguageRepository {
  final LanguageLocalDataSource localDataSource;

  LanguageRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Language>>> getLanguages() async {
    try {
      final result = await localDataSource.getLanguages();
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Lesson>>> getLessons(
    String languageCode,
  ) async {
    try {
      final result = await localDataSource.getLessons(languageCode);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<VocabularyItem>>> getVocabularyForLesson(
    String lessonId,
  ) async {
    try {
      final result = await localDataSource.getVocabularyForLessonModel(lessonId);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<VocabularyItem>>> getVocabularyByCategory(
    String languageCode,
    String category,
  ) async {
    try {
      final result = await localDataSource.getVocabularyByCategory(
        languageCode,
        category,
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<VocabularyItem>>> getAllVocabulary(
    String languageCode,
  ) async {
    try {
      final result = await localDataSource.getAllVocabulary(languageCode);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markVocabularyLearned(
    String vocabularyId,
    bool isLearned,
  ) async {
    try {
      await localDataSource.markVocabularyLearned(vocabularyId, isLearned);
      return const Right(null);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<QuizQuestion>>> getQuizQuestions(
    String languageCode,
    String category,
  ) async {
    try {
      final result = await localDataSource.getQuizQuestions(
        languageCode,
        category,
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveQuizResult(QuizResult result) async {
    try {
      await localDataSource.saveQuizResult(QuizResultModel.fromEntity(result));
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<QuizResult>>> getQuizResults(
    String languageCode,
  ) async {
    try {
      final result = await localDataSource.getQuizResults(languageCode);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getOverallStats(
    String languageCode,
  ) async {
    try {
      final result = await localDataSource.getOverallStats(languageCode);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
