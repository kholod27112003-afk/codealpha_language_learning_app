import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/usecases/get_quiz_questions.dart';
import '../../domain/usecases/save_quiz_result.dart';

enum QuizStatus { loading, inProgress, finished, error }

/// Drives a single quiz/practice-test session: loading questions,
/// tracking the current question, scoring answers, and persisting
/// the final result.
class QuizProvider extends ChangeNotifier {
  final GetQuizQuestions getQuizQuestions;
  final SaveQuizResult saveQuizResult;
  final Uuid _uuid = const Uuid();

  QuizProvider({
    required this.getQuizQuestions,
    required this.saveQuizResult,
  });

  List<QuizQuestion> _questions = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  String? _selectedAnswer;
  bool _hasAnswered = false;
  QuizStatus _status = QuizStatus.loading;
  String? _errorMessage;
  String _languageCode = '';
  String _category = '';

  List<QuizQuestion> get questions => _questions;
  int get currentIndex => _currentIndex;
  int get correctCount => _correctCount;
  String? get selectedAnswer => _selectedAnswer;
  bool get hasAnswered => _hasAnswered;
  QuizStatus get status => _status;
  String? get errorMessage => _errorMessage;
  QuizQuestion? get currentQuestion =>
      _questions.isEmpty || _currentIndex >= _questions.length
          ? null
          : _questions[_currentIndex];
  bool get isLastQuestion => _currentIndex >= _questions.length - 1;
  int get totalQuestions => _questions.length;

  Future<void> loadQuiz({
    required String languageCode,
    required String category,
  }) async {
    _status = QuizStatus.loading;
    _currentIndex = 0;
    _correctCount = 0;
    _selectedAnswer = null;
    _hasAnswered = false;
    _languageCode = languageCode;
    _category = category;
    notifyListeners();

    final result = await getQuizQuestions(
      languageCode: languageCode,
      category: category,
    );

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _status = QuizStatus.error;
      },
      (questions) {
        _questions = List.of(questions)..shuffle();
        _status = QuizStatus.inProgress;
      },
    );

    notifyListeners();
  }

  void selectAnswer(String answer) {
    if (_hasAnswered) return;
    _selectedAnswer = answer;
    _hasAnswered = true;
    if (currentQuestion != null && answer == currentQuestion!.correctAnswer) {
      _correctCount++;
    }
    notifyListeners();
  }

  bool isCorrectAnswer(String option) =>
      currentQuestion != null && option == currentQuestion!.correctAnswer;

  Future<void> nextQuestion() async {
    if (isLastQuestion) {
      _status = QuizStatus.finished;
      await _persistResult();
    } else {
      _currentIndex++;
      _selectedAnswer = null;
      _hasAnswered = false;
    }
    notifyListeners();
  }

  Future<void> _persistResult() async {
    final result = QuizResult(
      id: _uuid.v4(),
      languageCode: _languageCode,
      category: _category,
      totalQuestions: _questions.length,
      correctAnswers: _correctCount,
      takenAt: DateTime.now(),
    );
    await saveQuizResult(result);
  }
}
