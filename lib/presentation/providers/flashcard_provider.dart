import 'package:flutter/foundation.dart';

import '../../domain/entities/vocabulary_item.dart';
import '../../domain/usecases/get_flashcards_by_category.dart';
import '../../domain/usecases/mark_vocabulary_learned.dart';

/// Drives the flashcard practice flow: loading a deck filtered by
/// category, tracking which card is showing, and flip state.
class FlashcardProvider extends ChangeNotifier {
  final GetFlashcardsByCategory getFlashcardsByCategory;
  final MarkVocabularyLearned markVocabularyLearned;

  FlashcardProvider({
    required this.getFlashcardsByCategory,
    required this.markVocabularyLearned,
  });

  List<VocabularyItem> _deck = [];
  int _currentIndex = 0;
  bool _isFlipped = false;
  bool _isLoading = false;
  String? _errorMessage;

  List<VocabularyItem> get deck => _deck;
  int get currentIndex => _currentIndex;
  bool get isFlipped => _isFlipped;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDeckEmpty => _deck.isEmpty;
  bool get isLastCard => _currentIndex >= _deck.length - 1;
  VocabularyItem? get currentCard =>
      _deck.isEmpty ? null : _deck[_currentIndex];

  Future<void> loadDeck({
    required String languageCode,
    required String category,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _currentIndex = 0;
    _isFlipped = false;
    notifyListeners();

    final result = await getFlashcardsByCategory(
      languageCode: languageCode,
      category: category,
    );

    result.fold(
      (failure) => _errorMessage = failure.message,
      (items) => _deck = items,
    );

    _isLoading = false;
    notifyListeners();
  }

  void flip() {
    _isFlipped = !_isFlipped;
    notifyListeners();
  }

  void nextCard() {
    if (_currentIndex < _deck.length - 1) {
      _currentIndex++;
      _isFlipped = false;
      notifyListeners();
    }
  }

  void previousCard() {
    if (_currentIndex > 0) {
      _currentIndex--;
      _isFlipped = false;
      notifyListeners();
    }
  }

  Future<void> markCurrentAsKnown(bool known) async {
    final card = currentCard;
    if (card == null) return;

    final index = _currentIndex;
    _deck[index] = card.copyWith(isLearned: known);
    notifyListeners();

    await markVocabularyLearned(vocabularyId: card.id, isLearned: known);
  }
}
