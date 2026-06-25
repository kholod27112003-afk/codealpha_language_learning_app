LinguaLeap — Interactive Language Learning App

A Flutter app for learning new words, phrases, and sentences in a selected
language, with lessons, flashcards, practice quizzes, and a progress tracker.
Built with Clean Architecture and fully offline using a local SQLite database.

Features


Language selection — switch between Spanish, French, and German (easy
to extend with more languages in the seed data).
Lessons — grouped by category (Greetings, Numbers, Phrases, Grammar),
each showing vocabulary with translations, pronunciation guides, and
example sentences. Mark words as learned to track lesson progress.
Flashcards — tap-to-flip cards filtered by category, with "Got it" /
"Still learning" actions that feed back into your progress.
Practice quizzes — multiple-choice and translation questions per
category, with instant feedback and a final score screen.
Progress dashboard — words learned, lessons completed, quizzes taken,
and average quiz score, plus quiz history.
Offline-first — all data lives in a local SQLite database (via
sqflite), seeded on first launch. No backend required to run the app.


Architecture

The project follows Clean Architecture with three layers:

lib/
├── core/             # Shared utilities: theme, constants, error types, shared widgets
├── domain/           # Pure business logic — entities, repository interfaces, use cases
│   ├── entities/
│   ├── repositories/ # Abstract contracts only
│   └── usecases/
├── data/             # Implementation details — SQLite, models, repository implementation
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── presentation/      # UI — screens, widgets, Provider-based state management
│   ├── providers/
│   ├── screens/
│   └── widgets/
├── injector.dart      # Manual dependency injection wiring all layers together
├── app.dart           # Root widget: theme + MultiProvider setup
└── main.dart           # Entry point

The domain layer has zero dependencies on Flutter or SQLite — it only
defines entities and abstract repository contracts. The data layer
implements those contracts against a local SQLite database. The
presentation layer only talks to the domain layer's use cases, never
directly to data. This means you can swap SQLite for a remote backend
like Firebase by adding a new datasource and updating
LanguageRepositoryImpl, without touching any UI code.

Opening in Android Studio


Open Android Studio → File > Open → select this project's root folder
(the one containing pubspec.yaml).
Make sure you have the Flutter and Dart plugins installed
(Settings/Preferences > Plugins).
Android Studio should prompt to run flutter pub get automatically. If
not, open a terminal in the project root and run:


flutter pub get


If android/local.properties doesn't already have correct paths, set:


sdk.dir=<path to your Android SDK>
flutter.sdk=<path to your Flutter SDK>

Android Studio normally fills this in automatically on first sync.
5. Select an emulator or connected device, then Run (▶) or use
   flutter run from the terminal.

Requirements


Flutter 3.27+ / Dart 3.6+ (stable channel)
Android SDK with a minimum API level matching Flutter's default minSdk


Extending the app


Add a language: add an entry to SeedData.languages() plus matching
lessons(), vocabulary(), and quizQuestions() entries in
lib/data/datasources/local/seed_data.dart.
Sync with a backend (e.g. Firebase): create a
LanguageRemoteDataSource mirroring LanguageLocalDataSource's method
signatures, then update LanguageRepositoryImpl to fetch remote data and
upsert it into the local datasource for offline caching.