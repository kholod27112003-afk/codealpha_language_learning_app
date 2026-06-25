import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../domain/entities/lesson.dart';
import '../../providers/language_provider.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/language_selector.dart';
import '../../widgets/lesson_card.dart';
import '../lessons/lesson_detail_screen.dart';
import '../quiz/quiz_category_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onGoToFlashcards;

  const HomeScreen({super.key, this.onGoToFlashcards});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _init());
    }
  }

  Future<void> _init() async {
    final langProvider = context.read<LanguageProvider>();
    await langProvider.loadLanguages();
    final code = langProvider.selectedLanguage?.code;
    if (code != null && mounted) {
      await context.read<LessonProvider>().loadLessons(code);
      await context.read<ProgressProvider>().loadProgress(code);
    }
  }

  Future<void> _onLanguageChanged(String code) async {
    await context.read<LessonProvider>().loadLessons(code);
    await context.read<ProgressProvider>().loadProgress(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Consumer<LanguageProvider>(
              builder: (context, langProvider, _) {
                return LanguageSelector(
                  languages: langProvider.languages,
                  selected: langProvider.selectedLanguage,
                  onSelected: (lang) async {
                    await langProvider.selectLanguage(lang);
                    await _onLanguageChanged(lang.code);
                  },
                );
              },
            ),
          ),
        ],
      ),
      body: Consumer<LanguageProvider>(
        builder: (context, langProvider, _) {
          if (langProvider.isLoading) return const LoadingView();
          if (langProvider.errorMessage != null) {
            return ErrorView(
              message: langProvider.errorMessage!,
              onRetry: () => langProvider.loadLanguages(),
            );
          }

          final selected = langProvider.selectedLanguage;
          if (selected == null) {
            return const EmptyStateView(message: 'No languages available.');
          }

          return RefreshIndicator(
            onRefresh: () => _onLanguageChanged(selected.code),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ProgressSummaryCard(languageName: selected.name),
                const SizedBox(height: 20),
                const Text(
                  'Continue Learning',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Consumer<LessonProvider>(
                  builder: (context, lessonProvider, _) {
                    if (lessonProvider.isLoading) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final lessons = lessonProvider.lessons;
                    if (lessons.isEmpty) {
                      return const EmptyStateView(message: 'No lessons yet.');
                    }
                    final nextLesson = lessons.cast<Lesson>().firstWhere(
                          (l) => !l.isCompleted,
                      orElse: () => lessons.first,
                    );

                    return LessonCard(
                      lesson: nextLesson,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LessonDetailScreen(lesson: nextLesson),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Practice',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.style_outlined,
                        label: 'Flashcards',
                        color: AppTheme.primary,
                        onTap: () => widget.onGoToFlashcards?.call(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        icon: Icons.quiz_outlined,
                        label: 'Take a Quiz',
                        color: AppTheme.secondary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QuizCategoryScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  final String languageName;

  const _ProgressSummaryCard({required this.languageName});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProgressProvider>(
      builder: (context, progress, _) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Learning $languageName',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${progress.wordsLearned} of ${progress.totalWords} words learned',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.wordsProgress,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatPill(label: 'Lessons', value: '${progress.lessonsCompleted}'),
                  const SizedBox(width: 10),
                  _StatPill(label: 'Quizzes', value: '${progress.quizzesTaken}'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$value $label',
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
