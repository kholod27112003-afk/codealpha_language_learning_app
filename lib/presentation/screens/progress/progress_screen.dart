import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../domain/entities/quiz_result.dart';
import '../../providers/progress_provider.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Progress')),
      body: Consumer<ProgressProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const LoadingView();
          if (provider.errorMessage != null) {
            return ErrorView(message: provider.errorMessage!);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  _StatCard(
                    icon: Icons.translate,
                    label: 'Words Learned',
                    value: '${provider.wordsLearned}/${provider.totalWords}',
                    color: AppTheme.primary,
                  ),
                  _StatCard(
                    icon: Icons.menu_book,
                    label: 'Lessons Completed',
                    value: '${provider.lessonsCompleted}',
                    color: AppTheme.secondary,
                  ),
                  _StatCard(
                    icon: Icons.quiz,
                    label: 'Quizzes Taken',
                    value: '${provider.quizzesTaken}',
                    color: AppTheme.success,
                  ),
                  _StatCard(
                    icon: Icons.percent,
                    label: 'Average Score',
                    value: '${provider.averageScore.round()}%',
                    color: const Color(0xFFE8A93B),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Quiz History',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              if (provider.history.isEmpty)
                const EmptyStateView(
                  message: 'No quizzes taken yet. Try one from the Practice section!',
                  icon: Icons.history,
                )
              else
                ...provider.history.map((result) => _QuizHistoryTile(result: result)),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizHistoryTile extends StatelessWidget {
  final QuizResult result;

  const _QuizHistoryTile({required this.result});

  @override
  Widget build(BuildContext context) {
    final percent = result.scorePercent.round();
    final isGood = percent >= 70;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (isGood ? AppTheme.success : AppTheme.error).withValues(alpha: 0.12),
          child: Icon(
            isGood ? Icons.check : Icons.close,
            color: isGood ? AppTheme.success : AppTheme.error,
          ),
        ),
        title: Text(result.category, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(DateFormat.yMMMd().add_jm().format(result.takenAt)),
        trailing: Text(
          '$percent%',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: isGood ? AppTheme.success : AppTheme.error,
          ),
        ),
      ),
    );
  }
}
