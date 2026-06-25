import '../../domain/entities/vocabulary_item.dart';

/// Data-layer representation of [VocabularyItem], with (de)serialization
/// to/from the local SQLite database.
class VocabularyItemModel extends VocabularyItem {
  final String lessonId;

  const VocabularyItemModel({
    required super.id,
    required this.lessonId,
    required super.languageCode,
    required super.category,
    required super.term,
    required super.translation,
    super.pronunciation,
    super.exampleSentence,
    super.lessonOrder,
    super.isLearned,
  });

  factory VocabularyItemModel.fromMap(Map<String, dynamic> map) {
    return VocabularyItemModel(
      id: map['id'] as String,
      lessonId: map['lesson_id'] as String,
      languageCode: map['language_code'] as String,
      category: map['category'] as String,
      term: map['term'] as String,
      translation: map['translation'] as String,
      pronunciation: map['pronunciation'] as String?,
      exampleSentence: map['example_sentence'] as String?,
      lessonOrder: (map['lesson_order'] as int?) ?? 0,
      isLearned: (map['is_learned'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'language_code': languageCode,
      'category': category,
      'term': term,
      'translation': translation,
      'pronunciation': pronunciation,
      'example_sentence': exampleSentence,
      'lesson_order': lessonOrder,
      'is_learned': isLearned ? 1 : 0,
    };
  }
}
