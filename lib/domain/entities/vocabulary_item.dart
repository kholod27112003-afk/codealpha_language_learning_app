import 'package:equatable/equatable.dart';

/// A single word/phrase/sentence with its translation (domain entity).
/// Used both for flashcards and as building blocks of lessons.
class VocabularyItem extends Equatable {
  final String id;
  final String languageCode;
  final String category; // Vocabulary, Grammar, Phrases, Greetings, etc.
  final String term; // word/phrase/sentence in target language
  final String translation; // translation in user's base language
  final String? pronunciation; // optional phonetic guide
  final String? exampleSentence;
  final int lessonOrder; // ordering within its lesson/category
  final bool isLearned;

  const VocabularyItem({
    required this.id,
    required this.languageCode,
    required this.category,
    required this.term,
    required this.translation,
    this.pronunciation,
    this.exampleSentence,
    this.lessonOrder = 0,
    this.isLearned = false,
  });

  VocabularyItem copyWith({
    bool? isLearned,
  }) {
    return VocabularyItem(
      id: id,
      languageCode: languageCode,
      category: category,
      term: term,
      translation: translation,
      pronunciation: pronunciation,
      exampleSentence: exampleSentence,
      lessonOrder: lessonOrder,
      isLearned: isLearned ?? this.isLearned,
    );
  }

  @override
  List<Object?> get props => [
        id,
        languageCode,
        category,
        term,
        translation,
        pronunciation,
        exampleSentence,
        lessonOrder,
        isLearned,
      ];
}
