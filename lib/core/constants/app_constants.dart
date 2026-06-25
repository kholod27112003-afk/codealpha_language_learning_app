/// App-wide constants: strings, durations, and configuration values.
class AppConstants {
  AppConstants._();

  static const String appName = 'LinguaLeap';

  // Database
  static const String dbName = 'language_learning.db';
  static const int dbVersion = 1;

  static const String tableLanguages = 'languages';
  static const String tableLessons = 'lessons';
  static const String tableVocabulary = 'vocabulary';
  static const String tableQuizQuestions = 'quiz_questions';
  static const String tableUserProgress = 'user_progress';
  static const String tableQuizResults = 'quiz_results';

  // Shared preferences keys
  static const String prefSelectedLanguage = 'selected_language';
  static const String prefSeeded = 'data_seeded';

  // Categories
  static const List<String> categories = [
    'Vocabulary',
    'Grammar',
    'Phrases',
    'Greetings',
    'Numbers',
    'Travel',
  ];
}
