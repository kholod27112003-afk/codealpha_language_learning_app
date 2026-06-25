import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/state_views.dart';
import '../../providers/language_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../widgets/lesson_card.dart';
import 'lesson_detail_screen.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lessons')),
      body: Consumer2<LanguageProvider, LessonProvider>(
        builder: (context, langProvider, lessonProvider, _) {
          if (lessonProvider.isLoading) return const LoadingView();
          if (lessonProvider.errorMessage != null) {
            return ErrorView(
              message: lessonProvider.errorMessage!,
              onRetry: () {
                final code = langProvider.selectedLanguage?.code;
                if (code != null) lessonProvider.loadLessons(code);
              },
            );
          }

          final lessons = lessonProvider.lessons;
          if (lessons.isEmpty) {
            return const EmptyStateView(
              message: 'No lessons available for this language yet.',
              icon: Icons.menu_book_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final code = langProvider.selectedLanguage?.code;
              if (code != null) await lessonProvider.loadLessons(code);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: lessons.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final lesson = lessons[index];
                return LessonCard(
                  lesson: lesson,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonDetailScreen(lesson: lesson),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
