import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../utils/constants.dart';
import 'card_flip_animation.dart';

/// A large, interactive flashcard widget that flips to reveal its answer.
///
/// Shows the question on the front face and the answer on the back.
/// The [onShowAnswer] callback is fired when the answer is first revealed.
class FlashcardWidget extends StatefulWidget {
  final Flashcard flashcard;
  final VoidCallback? onShowAnswer;

  const FlashcardWidget({
    super.key,
    required this.flashcard,
    this.onShowAnswer,
  });

  @override
  State<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends State<FlashcardWidget> {
  bool _isFlipped = false;

  @override
  void didUpdateWidget(FlashcardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset flip when a different card is shown
    if (oldWidget.flashcard.id != widget.flashcard.id) {
      setState(() => _isFlipped = false);
    }
  }

  void _handleShowAnswer() {
    setState(() => _isFlipped = !_isFlipped);
    if (!_isFlipped) return; // only fire on first reveal
    widget.onShowAnswer?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final difficultyColor =
        kDifficultyColors[widget.flashcard.difficulty] ?? Colors.grey;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Card area ──────────────────────────────────────────────────────
        CardFlipAnimation(
          isFlipped: _isFlipped,
          front: _buildCardFace(
            context: context,
            isBack: false,
            text: widget.flashcard.question,
            label: 'QUESTION',
            labelIcon: Icons.help_outline_rounded,
            theme: theme,
            difficultyColor: difficultyColor,
          ),
          back: _buildCardFace(
            context: context,
            isBack: true,
            text: widget.flashcard.answer,
            label: 'ANSWER',
            labelIcon: Icons.lightbulb_outline_rounded,
            theme: theme,
            difficultyColor: difficultyColor,
          ),
        ),

        const SizedBox(height: 24),

        // ── Action button ──────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isFlipped
                ? OutlinedButton.icon(
                    key: const ValueKey('hide'),
                    onPressed: _handleShowAnswer,
                    icon: const Icon(Icons.visibility_off_outlined),
                    label: const Text('Hide Answer'),
                  )
                : FilledButton.icon(
                    key: const ValueKey('show'),
                    onPressed: _handleShowAnswer,
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Show Answer'),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardFace({
    required BuildContext context,
    required bool isBack,
    required String text,
    required String label,
    required IconData labelIcon,
    required ThemeData theme,
    required Color difficultyColor,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 260),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kCardRadius),
        gradient: isBack
            ? LinearGradient(
                colors: [
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.secondaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [
                  theme.colorScheme.surface,
                  theme.colorScheme.surfaceContainerHighest,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: isBack
              ? theme.colorScheme.primary.withValues(alpha: 0.3)
              : theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(labelIcon,
                        size: 16,
                        color: isBack
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: isBack
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                // Difficulty badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: difficultyColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.flashcard.difficulty,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: difficultyColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),

            // Main text
            SelectableText(
              text,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 1.5,
                color: theme.colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 20),

            // Category chip
            if (widget.flashcard.categoryName.isNotEmpty)
              Align(
                alignment: Alignment.bottomRight,
                child: Chip(
                  avatar: const Icon(Icons.folder_outlined, size: 14),
                  label: Text(widget.flashcard.categoryName),
                  visualDensity: VisualDensity.compact,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  backgroundColor:
                      theme.colorScheme.secondaryContainer.withValues(alpha: 0.6),
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
