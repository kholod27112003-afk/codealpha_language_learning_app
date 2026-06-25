import 'package:flutter/foundation.dart';

import '../../domain/entities/lesson.dart';
import '../../domain/entities/vocabulary_item.dart';
import '../../domain/usecases/get_lessons.dart';
import '../../domain/usecases/get_vocabulary_for_lesson.dart';
import '../../domain/usecases/mark_vocabulary_learned.dart';

/// Manages the lessons list for the selected language, plus the
/// vocabulary detail for whichever lesson is currently open.
class LessonProvider extends ChangeNotifier {
  final GetLessons getLessons;
  final GetVocabularyForLesson getVocabularyForLesson;
  final MarkVocabularyLearned markVocabularyLearned;

  LessonProvider({
    required this.getLessons,
    required this.getVocabularyForLesson,
    required this.markVocabularyLearned,
  });

  List<Lesson> _lessons = [];
  List<VocabularyItem> _currentLessonVocabulary = [];
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  String? _errorMessage;

  List<Lesson> get lessons => _lessons;
  List<VocabularyItem> get currentLessonVocabulary => _currentLessonVocabulary;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get errorMessage => _errorMessage;

  Future<void> loadLessons(String languageCode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getLessons(languageCode);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (lessons) => _lessons = lessons,
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadLessonVocabulary(String lessonId) async {
    _isLoadingDetail = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getVocabularyForLesson(lessonId);
    result.fold(
      (failure) => _errorMessage = failure.message,
      (items) => _currentLessonVocabulary = items,
    );

    _isLoadingDetail = false;
    notifyListeners();
  }

  Future<void> toggleLearned(VocabularyItem item, String lessonId) async {
    final newValue = !item.isLearned;

    // Optimistic UI update for instant feedback.
    final index = _currentLessonVocabulary.indexWhere((v) => v.id == item.id);
    if (index != -1) {
      _currentLessonVocabulary[index] = item.copyWith(isLearned: newValue);
      notifyListeners();
    }

    final result = await markVocabularyLearned(
      vocabularyId: item.id,
      isLearned: newValue,
    );

    result.fold(
      (failure) {
        // Revert on failure.
        if (index != -1) {
          _currentLessonVocabulary[index] = item;
          notifyListeners();
        }
      },
      (_) {},
    );
  }
}
