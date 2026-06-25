import 'package:equatable/equatable.dart';

/// Represents a selectable language for learning (domain entity).
class Language extends Equatable {
  final String code; // e.g. 'es', 'fr', 'de'
  final String name; // e.g. 'Spanish'
  final String flagEmoji; // e.g. '🇪🇸'

  const Language({
    required this.code,
    required this.name,
    required this.flagEmoji,
  });

  @override
  List<Object?> get props => [code, name, flagEmoji];
}
