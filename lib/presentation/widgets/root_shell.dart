import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../screens/home/home_screen.dart';
import '../screens/lessons/lessons_screen.dart';
import '../screens/flashcards/flashcards_screen.dart';
import '../screens/progress/progress_screen.dart';

/// Root navigation shell. Hosts the four primary sections of the app
/// behind a bottom navigation bar, matching the "clean and intuitive
/// UI" requirement from the spec.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  late final List<Widget> _screens = [
    HomeScreen(onGoToFlashcards: () => setState(() => _index = 2)),
    const LessonsScreen(),
    const FlashcardsScreen(),
    const ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.primary.withValues(alpha: 0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppTheme.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: AppTheme.primary),
            label: 'Lessons',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style, color: AppTheme.primary),
            label: 'Flashcards',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: AppTheme.primary),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
