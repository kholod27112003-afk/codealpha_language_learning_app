import 'package:flutter/foundation.dart';

import '../../domain/entities/quiz_result.dart';
import '../../domain/usecases/get_progress_stats.dart';

/// Drives the progress/stats screen: aggregate stats and quiz history
/// for the currently selected language.
class ProgressProvider extends ChangeNotifier {
  final GetProgressStats getProgressStats;

  ProgressProvider({required this.getProgressStats});

  Map<String, int> _stats = {};
  List<QuizResult> _history = [];
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, int> get stats => _stats;
  List<QuizResult> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get wordsLearned => _stats['wordsLearned'] ?? 0;
  int get totalWords => _stats['totalWords'] ?? 0;
  int get quizzesTaken => _stats['quizzesTaken'] ?? 0;
  int get lessonsCompleted => _stats['lessonsCompleted'] ?? 0;

  double get averageScore {
    final correct = _stats['totalCorrectAnswers'] ?? 0;
    final total = _stats['totalQuestionsAnswered'] ?? 0;
    if (total == 0) return 0;
    return (correct / total) * 100;
  }

  double get wordsProgress => totalWords == 0 ? 0 : wordsLearned / totalWords;

  Future<void> loadProgress(String languageCode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final statsResult = await getProgressStats.getOverallStats(languageCode);
    statsResult.fold(
      (failure) => _errorMessage = failure.message,
      (stats) => _stats = stats,
    );

    final historyResult = await getProgressStats.getQuizHistory(languageCode);
    historyResult.fold(
      (failure) => _errorMessage ??= failure.message,
      (history) => _history = history,
    );

    _isLoading = false;
    notifyListeners();
  }
}
