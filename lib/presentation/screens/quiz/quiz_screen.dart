import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../injector.dart';
import '../../providers/quiz_provider.dart';

class QuizScreen extends StatelessWidget {
  final String languageCode;
  final String category;

  const QuizScreen({super.key, required this.languageCode, required this.category});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<QuizProvider>(
      create: (_) => Injector.quizProvider
        ..loadQuiz(languageCode: languageCode, category: category),
      child: _QuizView(languageCode: languageCode, category: category),
    );
  }
}

class _QuizView extends StatelessWidget {
  final String languageCode;
  final String category;

  const _QuizView({required this.languageCode, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$category Quiz')),
      body: Consumer<QuizProvider>(
        builder: (context, provider, _) {
          switch (provider.status) {
            case QuizStatus.loading:
              return const LoadingView();
            case QuizStatus.error:
              return ErrorView(
                message: provider.errorMessage ?? 'Something went wrong.',
                onRetry: () => provider.loadQuiz(
                  languageCode: languageCode,
                  category: category,
                ),
              );
            case QuizStatus.finished:
              return _QuizResultView(provider: provider);
            case QuizStatus.inProgress:
              if (provider.questions.isEmpty) {
                return const EmptyStateView(
                  message: 'No quiz questions available for this category yet.',
                  icon: Icons.quiz_outlined,
                );
              }
              return _QuizQuestionView(provider: provider);
          }
        },
      ),
    );
  }
}

class _QuizQuestionView extends StatelessWidget {
  final QuizProvider provider;

  const _QuizQuestionView({required this.provider});

  @override
  Widget build(BuildContext context) {
    final question = provider.currentQuestion!;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (provider.currentIndex + 1) / provider.totalQuestions,
              minHeight: 8,
              backgroundColor: const Color(0xFFEDEFFB),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Question ${provider.currentIndex + 1} of ${provider.totalQuestions}',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          Text(
            question.questionText,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: ListView.separated(
              itemCount: question.options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final option = question.options[index];
                final isSelected = provider.selectedAnswer == option;
                final isCorrectOption = provider.isCorrectAnswer(option);

                Color? backgroundColor;
                Color borderColor = Colors.grey.shade200;
                if (provider.hasAnswered) {
                  if (isCorrectOption) {
                    backgroundColor = AppTheme.success.withValues(alpha: 0.12);
                    borderColor = AppTheme.success;
                  } else if (isSelected) {
                    backgroundColor = AppTheme.error.withValues(alpha: 0.1);
                    borderColor = AppTheme.error;
                  }
                }

                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: provider.hasAnswered ? null : () => provider.selectAnswer(option),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: backgroundColor ?? AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor, width: 1.4),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            option,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (provider.hasAnswered && isCorrectOption)
                          const Icon(Icons.check_circle, color: AppTheme.success),
                        if (provider.hasAnswered && isSelected && !isCorrectOption)
                          const Icon(Icons.cancel, color: AppTheme.error),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: provider.hasAnswered ? provider.nextQuestion : null,
            child: Text(provider.isLastQuestion ? 'Finish Quiz' : 'Next Question'),
          ),
        ],
      ),
    );
  }
}

class _QuizResultView extends StatelessWidget {
  final QuizProvider provider;

  const _QuizResultView({required this.provider});

  @override
  Widget build(BuildContext context) {
    final percent = provider.totalQuestions == 0
        ? 0
        : (provider.correctCount / provider.totalQuestions * 100).round();
    final isGood = percent >= 70;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isGood ? Icons.emoji_events : Icons.refresh,
              size: 72,
              color: isGood ? AppTheme.success : AppTheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              isGood ? 'Great job!' : 'Keep practicing!',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'You scored ${provider.correctCount} out of ${provider.totalQuestions} ($percent%)',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Categories'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
