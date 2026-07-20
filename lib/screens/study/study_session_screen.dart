import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/flashcard.dart';
import '../../providers/flashcard_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/flashcard_widget.dart';

/// The active study session screen.
///
/// Displays one card at a time with Previous / Next navigation,
/// "Got it right" / "Needs practice" feedback buttons,
/// and a completion summary at the end.
class StudySessionScreen extends StatefulWidget {
  /// Optional pre-filtered list to study. Defaults to the provider's full list.
  final List<Flashcard>? cards;

  const StudySessionScreen({super.key, this.cards});

  @override
  State<StudySessionScreen> createState() => _StudySessionScreenState();
}

class _StudySessionScreenState extends State<StudySessionScreen> {
  late List<Flashcard> _cards;
  int _currentIndex = 0;
  bool _sessionEnded = false;
  // Track which cards have had their answer shown this session
  final Set<int> _viewedIds = {};
  // Track cards the user marked as "Got it right"
  final Set<int> _completedIds = {};

  @override
  void initState() {
    super.initState();
    final provider = context.read<FlashcardProvider>();
    _cards = widget.cards ?? List.from(provider.flashcards);
    _startSession(provider);
  }

  Future<void> _startSession(FlashcardProvider provider) async {
    await provider.startStudySession();
  }

  Future<void> _endSession() async {
    if (_sessionEnded) return;
    _sessionEnded = true;
    await context.read<FlashcardProvider>().endStudySession();
    if (mounted) setState(() {});
  }

  void _goNext() {
    if (_currentIndex < _cards.length - 1) {
      setState(() => _currentIndex++);
    } else {
      _endSession();
    }
  }

  void _goPrevious() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
    }
  }

  Future<void> _onShowAnswer() async {
    final card = _cards[_currentIndex];
    if (card.id != null && !_viewedIds.contains(card.id)) {
      _viewedIds.add(card.id!);
      await context.read<FlashcardProvider>().recordViewed(card.id!);
    }
  }

  Future<void> _markCorrect() async {
    final card = _cards[_currentIndex];
    if (card.id != null) {
      _completedIds.add(card.id!);
      await context.read<FlashcardProvider>().recordCompleted(card.id!);
    }
    _goNext();
  }

  void _markNeedsPractice() => _goNext();

  @override
  Widget build(BuildContext context) {
    if (_cards.isEmpty) {
      return _buildEmptyState(context);
    }
    if (_sessionEnded) {
      return _buildCompletionScreen(context);
    }
    return _buildStudyScreen(context);
  }

  // ---------------------------------------------------------------------------
  // Study screen
  // ---------------------------------------------------------------------------
  Widget _buildStudyScreen(BuildContext context) {
    final theme = Theme.of(context);
    final card = _cards[_currentIndex];
    final isFirst = _currentIndex == 0;
    final isLast = _currentIndex == _cards.length - 1;
    final progress = (_currentIndex + 1) / _cards.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Session'),
        leading: BackButton(
          onPressed: () async {
            await _endSession();
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Card ${_currentIndex + 1} of ${_cards.length}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: kScreenPadding,
          child: Column(
            children: [
              const SizedBox(height: 16),
              // ── Flashcard ──────────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  child: FlashcardWidget(
                    key: ValueKey(card.id ?? _currentIndex),
                    flashcard: card,
                    onShowAnswer: _onShowAnswer,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Feedback buttons ───────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _markNeedsPractice,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Needs Practice'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                        side:
                            BorderSide(color: theme.colorScheme.error, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _markCorrect,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Got It Right'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Navigation buttons ─────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isFirst ? null : _goPrevious,
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 16),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _goNext,
                      icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      label: Text(isLast ? 'Finish' : 'Next'),
                      iconAlignment: IconAlignment.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Completion screen
  // ---------------------------------------------------------------------------
  Widget _buildCompletionScreen(BuildContext context) {
    final theme = Theme.of(context);
    final total = _cards.length;
    final completed = _completedIds.length;
    final percentage = total == 0 ? 0 : (completed / total * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Session Complete!')),
      body: SafeArea(
        child: Padding(
          padding: kScreenPadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Trophy icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events_rounded,
                    size: 56, color: Colors.white),
              ),
              const SizedBox(height: 28),
              Text(
                'Great Job!',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Session summary',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),

              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SummaryItem(
                    label: 'Cards Viewed',
                    value: '$total',
                    icon: Icons.visibility_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  _SummaryItem(
                    label: 'Got Right',
                    value: '$completed',
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF4CAF50),
                  ),
                  _SummaryItem(
                    label: 'Score',
                    value: '$percentage%',
                    icon: Icons.bar_chart_rounded,
                    color: theme.colorScheme.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 40),

              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.home_rounded),
                label: const Text('Back to Dashboard'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _currentIndex = 0;
                    _sessionEnded = false;
                    _viewedIds.clear();
                    _completedIds.clear();
                    _startSession(context.read<FlashcardProvider>());
                  });
                },
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Study Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study Session')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_rounded,
                size: 80, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            const Text(
              'No flashcards to study.\nAdd some cards first!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Summary item widget
// ---------------------------------------------------------------------------
class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
