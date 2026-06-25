import 'package:sqflite/sqflite.dart' hide DatabaseException;

import '../../../core/constants/app_constants.dart';
import '../../../core/error/exceptions.dart';
import '../../models/language_model.dart';
import '../../models/lesson_model.dart';
import '../../models/quiz_question_model.dart';
import '../../models/quiz_result_model.dart';
import '../../models/vocabulary_item_model.dart';
import 'database_helper.dart';

/// Local data source: the only place that issues raw SQL queries.
/// Throws typed [DatabaseException]/[NotFoundException]s on failure;
/// the repository implementation is responsible for converting these
/// into [Failure]s for the domain layer.
class LanguageLocalDataSource {
  final DatabaseHelper dbHelper;

  LanguageLocalDataSource({required this.dbHelper});

  Future<List<LanguageModel>> getLanguages() async {
    try {
      final db = await dbHelper.database;
      final rows = await db.query(AppConstants.tableLanguages);
      return rows.map(LanguageModel.fromMap).toList();
    } catch (e) {
      throw DatabaseException('Failed to load languages: $e');
    }
  }

  Future<List<LessonModel>> getLessons(String languageCode) async {
    try {
      final db = await dbHelper.database;
      final lessonRows = await db.query(
        AppConstants.tableLessons,
        where: 'language_code = ?',
        whereArgs: [languageCode],
        orderBy: 'order_index ASC',
      );

      final lessons = <LessonModel>[];
      for (final row in lessonRows) {
        final lessonId = row['id'] as String;
        final totalResult = await db.rawQuery(
          'SELECT COUNT(*) as cnt FROM ${AppConstants.tableVocabulary} WHERE lesson_id = ?',
          [lessonId],
        );
        final learnedResult = await db.rawQuery(
          'SELECT COUNT(*) as cnt FROM ${AppConstants.tableVocabulary} WHERE lesson_id = ? AND is_learned = 1',
          [lessonId],
        );
        final total = (totalResult.first['cnt'] as int?) ?? 0;
        final learned = (learnedResult.first['cnt'] as int?) ?? 0;

        lessons.add(LessonModel.fromMap({
          ...row,
          'total_items': total,
          'learned_items': learned,
        }));
      }
      return lessons;
    } catch (e) {
      throw DatabaseException('Failed to load lessons: $e');
    }
  }

  Future<List<VocabularyItemModel>> getVocabularyForLessonModel(
    String lessonId,
  ) async {
    try {
      final db = await dbHelper.database;
      final rows = await db.query(
        AppConstants.tableVocabulary,
        where: 'lesson_id = ?',
        whereArgs: [lessonId],
        orderBy: 'lesson_order ASC',
      );
      return rows.map(VocabularyItemModel.fromMap).toList();
    } catch (e) {
      throw DatabaseException('Failed to load vocabulary: $e');
    }
  }

  Future<List<VocabularyItemModel>> getVocabularyByCategory(
    String languageCode,
    String category,
  ) async {
    try {
      final db = await dbHelper.database;
      final rows = await db.query(
        AppConstants.tableVocabulary,
        where: 'language_code = ? AND category = ?',
        whereArgs: [languageCode, category],
        orderBy: 'lesson_order ASC',
      );
      return rows.map(VocabularyItemModel.fromMap).toList();
    } catch (e) {
      throw DatabaseException('Failed to load vocabulary by category: $e');
    }
  }

  Future<List<VocabularyItemModel>> getAllVocabulary(
    String languageCode,
  ) async {
    try {
      final db = await dbHelper.database;
      final rows = await db.query(
        AppConstants.tableVocabulary,
        where: 'language_code = ?',
        whereArgs: [languageCode],
        orderBy: 'lesson_order ASC',
      );
      return rows.map(VocabularyItemModel.fromMap).toList();
    } catch (e) {
      throw DatabaseException('Failed to load all vocabulary: $e');
    }
  }

  Future<void> markVocabularyLearned(
    String vocabularyId,
    bool isLearned,
  ) async {
    try {
      final db = await dbHelper.database;
      final count = await db.update(
        AppConstants.tableVocabulary,
        {'is_learned': isLearned ? 1 : 0},
        where: 'id = ?',
        whereArgs: [vocabularyId],
      );
      if (count == 0) {
        throw const NotFoundException('Vocabulary item not found.');
      }
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw DatabaseException('Failed to update vocabulary: $e');
    }
  }

  Future<List<QuizQuestionModel>> getQuizQuestions(
    String languageCode,
    String category,
  ) async {
    try {
      final db = await dbHelper.database;
      final rows = await db.query(
        AppConstants.tableQuizQuestions,
        where: 'language_code = ? AND category = ?',
        whereArgs: [languageCode, category],
      );
      return rows.map(QuizQuestionModel.fromMap).toList();
    } catch (e) {
      throw DatabaseException('Failed to load quiz questions: $e');
    }
  }

  Future<void> saveQuizResult(QuizResultModel result) async {
    try {
      final db = await dbHelper.database;
      await db.insert(
        AppConstants.tableQuizResults,
        result.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Failed to save quiz result: $e');
    }
  }

  Future<List<QuizResultModel>> getQuizResults(String languageCode) async {
    try {
      final db = await dbHelper.database;
      final rows = await db.query(
        AppConstants.tableQuizResults,
        where: 'language_code = ?',
        whereArgs: [languageCode],
        orderBy: 'taken_at DESC',
      );
      return rows.map(QuizResultModel.fromMap).toList();
    } catch (e) {
      throw DatabaseException('Failed to load quiz results: $e');
    }
  }

  Future<Map<String, int>> getOverallStats(String languageCode) async {
    try {
      final db = await dbHelper.database;

      final learnedWordsResult = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM ${AppConstants.tableVocabulary} WHERE language_code = ? AND is_learned = 1',
        [languageCode],
      );
      final totalWordsResult = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM ${AppConstants.tableVocabulary} WHERE language_code = ?',
        [languageCode],
      );
      final quizzesTakenResult = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM ${AppConstants.tableQuizResults} WHERE language_code = ?',
        [languageCode],
      );
      final totalCorrectResult = await db.rawQuery(
        'SELECT SUM(correct_answers) as total FROM ${AppConstants.tableQuizResults} WHERE language_code = ?',
        [languageCode],
      );
      final totalQuestionsResult = await db.rawQuery(
        'SELECT SUM(total_questions) as total FROM ${AppConstants.tableQuizResults} WHERE language_code = ?',
        [languageCode],
      );
      final lessonsCompletedResult = await db.rawQuery('''
        SELECT COUNT(*) as cnt FROM (
          SELECT l.id, COUNT(v.id) as total, SUM(v.is_learned) as learned
          FROM ${AppConstants.tableLessons} l
          LEFT JOIN ${AppConstants.tableVocabulary} v ON v.lesson_id = l.id
          WHERE l.language_code = ?
          GROUP BY l.id
          HAVING total > 0 AND learned = total
        )
      ''', [languageCode]);

      return {
        'wordsLearned': (learnedWordsResult.first['cnt'] as int?) ?? 0,
        'totalWords': (totalWordsResult.first['cnt'] as int?) ?? 0,
        'quizzesTaken': (quizzesTakenResult.first['cnt'] as int?) ?? 0,
        'totalCorrectAnswers': (totalCorrectResult.first['total'] as int?) ?? 0,
        'totalQuestionsAnswered':
            (totalQuestionsResult.first['total'] as int?) ?? 0,
        'lessonsCompleted': (lessonsCompletedResult.first['cnt'] as int?) ?? 0,
      };
    } catch (e) {
      throw DatabaseException('Failed to load progress stats: $e');
    }
  }
}
