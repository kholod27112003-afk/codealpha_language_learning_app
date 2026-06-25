import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../domain/entities/lesson.dart';
import '../../../domain/entities/vocabulary_item.dart';
import '../../providers/lesson_provider.dart';

class LessonDetailScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonDetailScreen({super.key, required this.lesson});

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LessonProvider>().loadLessonVocabulary(widget.lesson.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: Consumer<LessonProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingDetail) return const LoadingView();
          if (provider.errorMessage != null) {
            return ErrorView(
              message: provider.errorMessage!,
              onRetry: () => provider.loadLessonVocabulary(widget.lesson.id),
            );
          }

          final items = provider.currentLessonVocabulary;
          if (items.isEmpty) {
            return const EmptyStateView(message: 'No words in this lesson yet.');
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              return _VocabularyTile(
                item: item,
                onToggleLearned: () =>
                    provider.toggleLearned(item, widget.lesson.id),
              );
            },
          );
        },
      ),
    );
  }
}

class _VocabularyTile extends StatelessWidget {
  final VocabularyItem item;
  final VoidCallback onToggleLearned;

  const _VocabularyTile({required this.item, required this.onToggleLearned});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        item.term,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      if (item.pronunciation != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          '/${item.pronunciation}/',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.translation,
                    style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                  ),
                  if (item.exampleSentence != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F2FB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.exampleSentence!,
                        style: const TextStyle(fontSize: 12.5, color: AppTheme.textPrimary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onToggleLearned,
              icon: Icon(
                item.isLearned ? Icons.check_circle : Icons.check_circle_outline,
                color: item.isLearned ? AppTheme.success : AppTheme.textSecondary,
              ),
              tooltip: item.isLearned ? 'Learned' : 'Mark as learned',
            ),
          ],
        ),
      ),
    );
  }
}
