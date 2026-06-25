import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/language.dart';
import '../../domain/usecases/get_languages.dart';

/// Holds the list of available languages and the user's current
/// selection, persisting the selection across app restarts.
class LanguageProvider extends ChangeNotifier {
  final GetLanguages getLanguages;

  LanguageProvider({required this.getLanguages});

  List<Language> _languages = [];
  Language? _selectedLanguage;
  bool _isLoading = false;
  String? _errorMessage;

  List<Language> get languages => _languages;
  Language? get selectedLanguage => _selectedLanguage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadLanguages() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getLanguages();
    List<Language>? loadedLanguages;
    result.fold(
      (failure) => _errorMessage = failure.message,
      (languages) => loadedLanguages = languages,
    );

    if (loadedLanguages != null) {
      _languages = loadedLanguages!;
      await _restoreSelectedLanguage();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _restoreSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(AppConstants.prefSelectedLanguage);

    if (savedCode != null) {
      _selectedLanguage = _languages.where((l) => l.code == savedCode).firstOrNull;
    }
    _selectedLanguage ??= _languages.isNotEmpty ? _languages.first : null;
  }

  Future<void> selectLanguage(Language language) async {
    _selectedLanguage = language;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefSelectedLanguage, language.code);
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
