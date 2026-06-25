import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../providers/flashcard_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/category_chips_row.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  String _selectedCategory = 'All';
  String? _loadedForLanguage;

  List<String> get _categories => ['All', ...AppConstants.categories];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = context.read<LanguageProvider>().selectedLanguage?.code;
    if (code != null && code != _loadedForLanguage) {
      _loadedForLanguage = code;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDeck());
    }
  }

  Future<void> _loadDeck() async {
    final code = context.read<LanguageProvider>().selectedLanguage?.code;
    if (code == null) return;
    await context.read<FlashcardProvider>().loadDeck(
          languageCode: code,
          category: _selectedCategory,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards')),
      body: Column(
        children: [
          const SizedBox(height: 8),
          CategoryChipsRow(
            categories: _categories,
            selected: _selectedCategory,
            onSelected: (category) {
              setState(() => _selectedCategory = category);
              _loadDeck();
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Consumer<FlashcardProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) return const LoadingView();
                if (provider.errorMessage != null) {
                  return ErrorView(
                    message: provider.errorMessage!,
                    onRetry: _loadDeck,
                  );
                }
                if (provider.isDeckEmpty) {
                  return const EmptyStateView(
                    message: 'No flashcards in this category yet.',
                    icon: Icons.style_outlined,
                  );
                }
                return _FlashcardDeckView(provider: provider);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FlashcardDeckView extends StatelessWidget {
  final FlashcardProvider provider;

  const _FlashcardDeckView({required this.provider});

  @override
  Widget build(BuildContext context) {
    final card = provider.currentCard!;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'Card ${provider.currentIndex + 1} of ${provider.deck.length}',
            style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GestureDetector(
              onTap: provider.flip,
              child: _FlipCard(
                isFlipped: provider.isFlipped,
                front: _CardFace(
                  text: card.term,
                  subtitle: card.pronunciation != null ? '/${card.pronunciation}/' : null,
                  gradientColors: const [AppTheme.primary, AppTheme.primaryDark],
                ),
                back: _CardFace(
                  text: card.translation,
                  subtitle: card.exampleSentence,
                  gradientColors: const [AppTheme.secondary, Color(0xFF1A9D85)],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => provider.markCurrentAsKnown(false),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Still learning'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => provider.markCurrentAsKnown(true),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Got it'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: provider.currentIndex > 0 ? provider.previousCard : null,
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Previous'),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: !provider.isLastCard ? provider.nextCard : null,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A 3D-style flip card. Rotates around the Y axis and swaps which
/// face is rendered at the halfway point of the animation, so the
/// "back" face is never shown mirrored.
class _FlipCard extends StatefulWidget {
  final bool isFlipped;
  final Widget front;
  final Widget back;

  const _FlipCard({
    required this.isFlipped,
    required this.front,
    required this.back,
  });

  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: widget.isFlipped ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(_FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlipped != oldWidget.isFlipped) {
      if (widget.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final angle = _controller.value * math.pi;
        final showFront = angle < math.pi / 2;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()..rotateY(angle),
          child: showFront
              ? widget.front
              : Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(math.pi),
                  child: widget.back,
                ),
        );
      },
    );
  }
}

class _CardFace extends StatelessWidget {
  final String text;
  final String? subtitle;
  final List<Color> gradientColors;

  const _CardFace({
    required this.text,
    required this.gradientColors,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 12),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 18),
            const Text(
              'Tap to flip',
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
