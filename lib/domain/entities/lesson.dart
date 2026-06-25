import 'package:equatable/equatable.dart';


/// A lesson groups several [VocabularyItem]s under one topic/category
/// for a given language (domain entity).
class Lesson extends Equatable {
  final String id;
  final String languageCode;
  final String title;
  final String category;
  final String description;
  final int order;
  final int totalItems;
  final int learnedItems;

  const Lesson({
    required this.id,
    required this.languageCode,
    required this.title,
    required this.category,
    required this.description,
    required this.order,
    this.totalItems = 0,
    this.learnedItems = 0,
  });

  double get progress => totalItems == 0 ? 0 : learnedItems / totalItems;
  bool get isCompleted => totalItems > 0 && learnedItems >= totalItems;

  Lesson copyWith({int? totalItems, int? learnedItems}) {
    return Lesson(          // ← Lesson مش LessonModel
      id: id,
      languageCode: languageCode,
      title: title,
      category: category,
      description: description,
      order: order,
      totalItems: totalItems ?? this.totalItems,
      learnedItems: learnedItems ?? this.learnedItems,
    );
  }

  @override
  List<Object?> get props =>
      [id, languageCode, title, category, description, order, totalItems, learnedItems];
}
