import '../../domain/entities/language.dart';

/// Data-layer representation of [Language], with (de)serialization
/// to/from the local database / static seed data.
class LanguageModel extends Language {
  const LanguageModel({
    required super.code,
    required super.name,
    required super.flagEmoji,
  });

  factory LanguageModel.fromMap(Map<String, dynamic> map) {
    return LanguageModel(
      code: map['code'] as String,
      name: map['name'] as String,
      flagEmoji: map['flag_emoji'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      'flag_emoji': flagEmoji,
    };
  }

  factory LanguageModel.fromEntity(Language language) {
    return LanguageModel(
      code: language.code,
      name: language.name,
      flagEmoji: language.flagEmoji,
    );
  }
}
