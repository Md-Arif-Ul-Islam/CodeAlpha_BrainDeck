import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/study_session.dart';
import '../../providers/flashcard_provider.dart';
import '../../utils/constants.dart';
import 'study_session_screen.dart';

/// Home dashboard that shows study statistics and allows starting a session.
class StudyDashboardScreen extends StatelessWidget {
  const StudyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<FlashcardProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Fancy app bar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                kAppName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -20,
                      bottom: -40,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Stats row ───────────────────────────────────────────
                _StatsRow(provider: provider),
                const SizedBox(height: 24),

                // ── Difficulty breakdown ─────────────────────────────────
                _DifficultyBreakdown(provider: provider),
                const SizedBox(height: 24),

                // ── Quick actions ────────────────────────────────────────
                Text(
                  'Quick Actions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _StartStudyButton(provider: provider),
                const SizedBox(height: 24),

                // ── Recent sessions ──────────────────────────────────────
                if (provider.recentSessions.isNotEmpty) ...[
                  Text(
                    'Recent Sessions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...provider.recentSessions.map(
                    (s) => _SessionTile(session: s),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sub-widgets
// ---------------------------------------------------------------------------

class _StatsRow extends StatelessWidget {
  final FlashcardProvider provider;
  const _StatsRow({required this.provider});

  @override
  Widget build(BuildContext context) {
    final stats = provider.stats;
    return Row(
      children: [
        _StatCard(
          label: 'Total Cards',
          value: '${provider.totalCards}',
          icon: Icons.style_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Sessions',
          value: '${stats['session_count'] ?? 0}',
          icon: Icons.history_edu_rounded,
          color: Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Completed',
          value: '${stats['total_completed'] ?? 0}',
          icon: Icons.check_circle_outline_rounded,
          color: const Color(0xFF4CAF50),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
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
        ),
      ),
    );
  }
}

class _DifficultyBreakdown extends StatelessWidget {
  final FlashcardProvider provider;
  const _DifficultyBreakdown({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final byDifficulty = provider.cardsByDifficulty;
    final total = provider.totalCards;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cards by Difficulty',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...kDifficultyLevels.map((d) {
              final count = byDifficulty[d] ?? 0;
              final fraction = total == 0 ? 0.0 : count / total;
              final color = kDifficultyColors[d]!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(d,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: color,
                              fontSize: 13,
                            )),
                        Text('$count cards',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: fraction,
                        backgroundColor: color.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _StartStudyButton extends StatelessWidget {
  final FlashcardProvider provider;
  const _StartStudyButton({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasCards = provider.totalCards > 0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: hasCards
            ? LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: hasCards ? null : theme.colorScheme.surfaceContainerHighest,
      ),
      child: InkWell(
        onTap: hasCards
            ? () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const StudySessionScreen(),
                  ),
                )
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.play_circle_filled_rounded,
                size: 28,
                color: hasCards
                    ? Colors.white
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Text(
                hasCards ? 'Start Study Session' : 'Add cards to start',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: hasCards
                      ? Colors.white
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionTile extends StatelessWidget {
  final StudySession session;
  const _SessionTile({required this.session});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = DateTime.tryParse(session.startTime);
    final dateStr = start != null
        ? '${start.day}/${start.month}/${start.year}  ${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}'
        : '—';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.history_edu_rounded,
              color: theme.colorScheme.primary, size: 20),
        ),
        title: Text(
          dateStr,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          'Viewed: ${session.cardsViewed}  •  Completed: ${session.cardsCompleted}',
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
