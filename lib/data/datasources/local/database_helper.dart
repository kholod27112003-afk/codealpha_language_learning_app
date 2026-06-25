import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../../core/constants/app_constants.dart';
import 'seed_data.dart';

/// Wraps the raw sqflite [Database] instance, owns schema creation,
/// and seeds initial demo content on first launch. This is the only
/// class in the app that knows about SQL — everything above it talks
/// in terms of typed models/entities.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, AppConstants.dbName);

    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.tableLanguages} (
        code TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        flag_emoji TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableLessons} (
        id TEXT PRIMARY KEY,
        language_code TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        order_index INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableVocabulary} (
        id TEXT PRIMARY KEY,
        lesson_id TEXT NOT NULL,
        language_code TEXT NOT NULL,
        category TEXT NOT NULL,
        term TEXT NOT NULL,
        translation TEXT NOT NULL,
        pronunciation TEXT,
        example_sentence TEXT,
        lesson_order INTEGER NOT NULL DEFAULT 0,
        is_learned INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableQuizQuestions} (
        id TEXT PRIMARY KEY,
        language_code TEXT NOT NULL,
        category TEXT NOT NULL,
        type TEXT NOT NULL,
        question_text TEXT NOT NULL,
        options TEXT NOT NULL,
        correct_answer TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableQuizResults} (
        id TEXT PRIMARY KEY,
        language_code TEXT NOT NULL,
        category TEXT NOT NULL,
        total_questions INTEGER NOT NULL,
        correct_answers INTEGER NOT NULL,
        taken_at INTEGER NOT NULL
      )
    ''');

    await _seed(db);
  }

  /// Populates tables with demo content so the app is immediately
  /// usable offline. Mirrors what would otherwise be pulled once
  /// from a backend like Firebase and cached locally.
  Future<void> _seed(Database db) async {
    final batch = db.batch();

    for (final lang in SeedData.languages()) {
      batch.insert(AppConstants.tableLanguages, lang.toMap());
    }
    for (final lesson in SeedData.lessons()) {
      batch.insert(AppConstants.tableLessons, lesson.toMap());
    }
    for (final vocab in SeedData.vocabulary()) {
      batch.insert(AppConstants.tableVocabulary, vocab.toMap());
    }
    for (final question in SeedData.quizQuestions()) {
      batch.insert(AppConstants.tableQuizQuestions, question.toMap());
    }

    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
