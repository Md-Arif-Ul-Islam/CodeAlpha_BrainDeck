import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../utils/constants.dart';

/// A compact list tile representing a single flashcard.
///
/// Shows question, category, and difficulty badge.
/// Provides edit and delete icon-buttons.
class FlashcardTile extends StatelessWidget {
  final Flashcard flashcard;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const FlashcardTile({
    super.key,
    required this.flashcard,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final difficultyColor =
        kDifficultyColors[flashcard.difficulty] ?? Colors.grey;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(kCardRadius),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leading difficulty indicator bar
              Container(
                width: 4,
                height: 56,
                decoration: BoxDecoration(
                  color: difficultyColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 14),

              // Text column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question
                    Text(
                      flashcard.question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Category + difficulty chips
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (flashcard.categoryName.isNotEmpty)
                          _SmallChip(
                            label: flashcard.categoryName,
                            icon: Icons.folder_outlined,
                            color: theme.colorScheme.primary.withValues(alpha: 0.12),
                            labelColor: theme.colorScheme.primary,
                          ),
                        _SmallChip(
                          label: flashcard.difficulty,
                          icon: Icons.bar_chart_rounded,
                          color: difficultyColor.withValues(alpha: 0.12),
                          labelColor: difficultyColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action buttons
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: onEdit,
                    tooltip: 'Edit',
                    color: theme.colorScheme.primary,
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: onDelete,
                    tooltip: 'Delete',
                    color: theme.colorScheme.error,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact chip used inside [FlashcardTile].
class _SmallChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color labelColor;

  const _SmallChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: labelColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}
