import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/lesson.dart';

class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onTap;

  const LessonCard({super.key, required this.lesson, required this.onTap});

  IconData get _categoryIcon {
    switch (lesson.category) {
      case 'Greetings':
        return Icons.waving_hand_outlined;
      case 'Numbers':
        return Icons.pin_outlined;
      case 'Phrases':
        return Icons.chat_bubble_outline;
      case 'Grammar':
        return Icons.menu_book_outlined;
      case 'Travel':
        return Icons.flight_takeoff_outlined;
      default:
        return Icons.translate_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: lesson.isCompleted
                      ? AppTheme.success.withValues(alpha: 0.12)
                      : AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  lesson.isCompleted ? Icons.check_circle : _categoryIcon,
                  color: lesson.isCompleted ? AppTheme.success : AppTheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: lesson.progress,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFEDEFFB),
                        valueColor: AlwaysStoppedAnimation(
                          lesson.isCompleted ? AppTheme.success : AppTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${lesson.learnedItems}/${lesson.totalItems} words learned',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
