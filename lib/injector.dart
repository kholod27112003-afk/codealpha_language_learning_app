import 'data/datasources/local/database_helper.dart';
import 'data/datasources/local/language_local_data_source.dart';
import 'data/repositories/language_repository_impl.dart';
import 'domain/repositories/language_repository.dart';
import 'domain/usecases/get_flashcards_by_category.dart';
import 'domain/usecases/get_languages.dart';
import 'domain/usecases/get_lessons.dart';
import 'domain/usecases/get_progress_stats.dart';
import 'domain/usecases/get_quiz_questions.dart';
import 'domain/usecases/get_vocabulary_for_lesson.dart';
import 'domain/usecases/mark_vocabulary_learned.dart';
import 'domain/usecases/save_quiz_result.dart';
import 'presentation/providers/flashcard_provider.dart';
import 'presentation/providers/language_provider.dart';
import 'presentation/providers/lesson_provider.dart';
import 'presentation/providers/progress_provider.dart';
import 'presentation/providers/quiz_provider.dart';

/// Lightweight manual dependency injection container.
///
/// Wires the layers together in one place — data sources up through
/// repositories, use cases, and finally presentation-layer providers —
/// so `main.dart` stays declarative and no layer reaches across
/// architecture boundaries to construct its own dependencies.
class Injector {
  Injector._();

  static late LanguageRepository _repository;

  static void setup() {
    final dbHelper = DatabaseHelper.instance;
    final localDataSource = LanguageLocalDataSource(dbHelper: dbHelper);
    _repository = LanguageRepositoryImpl(localDataSource: localDataSource);
  }

  static LanguageProvider get languageProvider => LanguageProvider(
        getLanguages: GetLanguages(_repository),
      );

  static LessonProvider get lessonProvider => LessonProvider(
        getLessons: GetLessons(_repository),
        getVocabularyForLesson: GetVocabularyForLesson(_repository),
        markVocabularyLearned: MarkVocabularyLearned(_repository),
      );

  static FlashcardProvider get flashcardProvider => FlashcardProvider(
        getFlashcardsByCategory: GetFlashcardsByCategory(_repository),
        markVocabularyLearned: MarkVocabularyLearned(_repository),
      );

  static QuizProvider get quizProvider => QuizProvider(
        getQuizQuestions: GetQuizQuestions(_repository),
        saveQuizResult: SaveQuizResult(_repository),
      );

  static ProgressProvider get progressProvider => ProgressProvider(
        getProgressStats: GetProgressStats(_repository),
      );
}
