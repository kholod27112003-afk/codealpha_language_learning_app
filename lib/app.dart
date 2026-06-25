import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'injector.dart';
import 'presentation/providers/flashcard_provider.dart';
import 'presentation/providers/language_provider.dart';
import 'presentation/providers/lesson_provider.dart';
import 'presentation/providers/progress_provider.dart';
import 'presentation/widgets/root_shell.dart';

class LanguageLearningApp extends StatelessWidget {
  const LanguageLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LanguageProvider>(
          create: (_) => Injector.languageProvider,
        ),
        ChangeNotifierProvider<LessonProvider>(
          create: (_) => Injector.lessonProvider,
        ),
        ChangeNotifierProvider<FlashcardProvider>(
          create: (_) => Injector.flashcardProvider,
        ),
        ChangeNotifierProvider<ProgressProvider>(
          create: (_) => Injector.progressProvider,
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const RootShell(),
      ),
    );
  }
}
