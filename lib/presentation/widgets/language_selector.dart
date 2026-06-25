import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/language.dart';

class LanguageSelector extends StatelessWidget {
  final List<Language> languages;
  final Language? selected;
  final ValueChanged<Language> onSelected;

  const LanguageSelector({
    super.key,
    required this.languages,
    required this.selected,
    required this.onSelected,
  });

  void _openPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Choose a language',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
                ...languages.map((lang) {
                  final isSelected = lang.code == selected?.code;
                  return ListTile(
                    leading: Text(lang.flagEmoji, style: const TextStyle(fontSize: 24)),
                    title: Text(lang.name),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: AppTheme.primary)
                        : null,
                    onTap: () {
                      onSelected(lang);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openPicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selected?.flagEmoji ?? '🌐', style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Text(
              selected?.name ?? 'Select',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 18, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}
