import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/flashcard.dart';
import '../../providers/flashcard_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/flashcard_tile.dart';
import '../study/study_session_screen.dart';
import '../edit_flashcard/edit_flashcard_screen.dart';

/// Displays all flashcards in a searchable, filterable list.
class FlashcardListScreen extends StatefulWidget {
  const FlashcardListScreen({super.key});

  @override
  State<FlashcardListScreen> createState() => _FlashcardListScreenState();
}

class _FlashcardListScreenState extends State<FlashcardListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<FlashcardProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Flashcards'),
        actions: [
          if (provider.flashcards.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                '${provider.flashcards.length} cards',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (q) => provider.search(q),
              decoration: InputDecoration(
                hintText: 'Search questions, answers, categories…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          provider.search('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // ── Filter chips row ──────────────────────────────────────────
          _FilterChipsRow(provider: provider),

          // ── List ──────────────────────────────────────────────────────
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.flashcards.isEmpty
                    ? _EmptyState(hasFilters: _hasActiveFilters(provider))
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 80),
                        itemCount: provider.flashcards.length,
                        itemBuilder: (context, index) {
                          final card = provider.flashcards[index];
                          return FlashcardTile(
                            flashcard: card,
                            onTap: () => _studySingleCard(context, card),
                            onEdit: () => _editCard(context, card),
                            onDelete: () => _deleteCard(context, provider, card),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  bool _hasActiveFilters(FlashcardProvider provider) {
    return provider.selectedCategoryId != null ||
        provider.selectedDifficulty.isNotEmpty ||
        provider.searchQuery.isNotEmpty;
  }

  void _studySingleCard(BuildContext context, Flashcard card) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudySessionScreen(cards: [card]),
      ),
    );
  }

  void _editCard(BuildContext context, Flashcard card) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditFlashcardScreen(flashcard: card)),
    );
  }

  Future<void> _deleteCard(
    BuildContext context,
    FlashcardProvider provider,
    Flashcard card,
  ) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete Flashcard',
      message: 'Are you sure you want to delete this flashcard?\n\n"${card.question}"',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    );
    if (confirmed == true && card.id != null) {
      await provider.deleteFlashcard(card.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Flashcard deleted'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(label: 'OK', onPressed: () {}),
          ),
        );
      }
    }
  }
}

// ---------------------------------------------------------------------------
// Filter chips
// ---------------------------------------------------------------------------
class _FilterChipsRow extends StatelessWidget {
  final FlashcardProvider provider;
  const _FilterChipsRow({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasActive = provider.selectedCategoryId != null ||
        provider.selectedDifficulty.isNotEmpty;

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // Clear all
          if (hasActive) ...[
            ActionChip(
              label: const Text('Clear'),
              avatar: const Icon(Icons.filter_list_off_rounded, size: 16),
              onPressed: provider.clearFilters,
              backgroundColor:
                  theme.colorScheme.errorContainer.withValues(alpha: 0.4),
            ),
            const SizedBox(width: 8),
          ],

          // Category chips
          ...provider.categories.map(
            (cat) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(cat.name),
                selected: provider.selectedCategoryId == cat.id,
                onSelected: (_) {
                  if (provider.selectedCategoryId == cat.id) {
                    provider.setCategory(null);
                  } else {
                    provider.setCategory(cat.id);
                  }
                },
                selectedColor: theme.colorScheme.primaryContainer,
              ),
            ),
          ),

          const SizedBox(width: 4),
          const VerticalDivider(indent: 4, endIndent: 4),
          const SizedBox(width: 4),

          // Difficulty chips
          ...kDifficultyLevels.map(
            (d) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(d),
                selected: provider.selectedDifficulty == d,
                onSelected: (_) {
                  if (provider.selectedDifficulty == d) {
                    provider.setDifficulty('');
                  } else {
                    provider.setDifficulty(d);
                  }
                },
                selectedColor:
                    (kDifficultyColors[d] ?? Colors.grey).withValues(alpha: 0.2),
                checkmarkColor: kDifficultyColors[d],
                labelStyle: TextStyle(
                  color: provider.selectedDifficulty == d
                      ? kDifficultyColors[d]
                      : null,
                  fontWeight: provider.selectedDifficulty == d
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state
// ---------------------------------------------------------------------------
class _EmptyState extends StatelessWidget {
  final bool hasFilters;
  const _EmptyState({required this.hasFilters});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilters ? Icons.search_off_rounded : Icons.style_outlined,
            size: 72,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters
                ? 'No cards match your filters.'
                : 'No flashcards yet.\nTap "Add" to create your first card!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
