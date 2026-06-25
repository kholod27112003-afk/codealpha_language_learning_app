import '../../domain/entities/lesson.dart';

/// Data-layer representation of [Lesson], with (de)serialization
/// to/from the local SQLite database.
class LessonModel extends Lesson {
  const LessonModel({
    required super.id,
    required super.languageCode,
    required super.title,
    required super.category,
    required super.description,
    required super.order,
    super.totalItems,
    super.learnedItems,
  });

  factory LessonModel.fromMap(Map<String, dynamic> map) {
    return LessonModel(
      id: map['id'] as String,
      languageCode: map['language_code'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      order: map['order_index'] as int,
      totalItems: (map['total_items'] as int?) ?? 0,
      learnedItems: (map['learned_items'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'language_code': languageCode,
      'title': title,
      'category': category,
      'description': description,
      'order_index': order,
    };
  }
}
