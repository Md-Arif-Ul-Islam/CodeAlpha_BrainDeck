import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/flashcard_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/confirmation_dialog.dart';

/// Settings screen for theme control, statistics overview, and database reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<FlashcardProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: kScreenPadding,
        children: [
          // ── Appearance ─────────────────────────────────────────────────
          _SettingsSection(
            title: 'Appearance',
            children: [
              _ThemeTile(provider: provider),
            ],
          ),
          const SizedBox(height: 16),

          // ── Study Statistics ───────────────────────────────────────────
          _SettingsSection(
            title: 'Study Statistics',
            children: [
              _StatRow(
                label: 'Total Flashcards',
                value: '${provider.totalCards}',
                icon: Icons.style_rounded,
                color: theme.colorScheme.primary,
              ),
              _StatRow(
                label: 'Study Sessions',
                value: '${provider.stats['session_count'] ?? 0}',
                icon: Icons.history_edu_rounded,
                color: theme.colorScheme.secondary,
              ),
              _StatRow(
                label: 'Cards Viewed',
                value: '${provider.stats['total_viewed'] ?? 0}',
                icon: Icons.visibility_rounded,
                color: const Color(0xFF2196F3),
              ),
              _StatRow(
                label: 'Cards Completed',
                value: '${provider.stats['total_completed'] ?? 0}',
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF4CAF50),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Category Breakdown ─────────────────────────────────────────
          _SettingsSection(
            title: 'Categories (${provider.categories.length})',
            children: provider.categories
                .map((c) => ListTile(
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.folder_outlined,
                            color: theme.colorScheme.primary, size: 18),
                      ),
                      title: Text(c.name),
                      dense: true,
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),

          // ── Data Management ────────────────────────────────────────────
          _SettingsSection(
            title: 'Data Management',
            children: [
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.restore_rounded,
                      color: theme.colorScheme.error, size: 18),
                ),
                title: const Text('Reset to Defaults'),
                subtitle: const Text(
                  'Deletes all custom cards and restores the 30 sample flashcards.',
                ),
                trailing:
                    Icon(Icons.chevron_right, color: theme.colorScheme.error),
                onTap: () => _confirmReset(context, provider),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── About ──────────────────────────────────────────────────────
          _SettingsSection(
            title: 'About',
            children: [
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.info_outline_rounded,
                      color: theme.colorScheme.secondary, size: 18),
                ),
                title: const Text('BrainDeck'),
                subtitle: const Text('v1.0.0  •  Built with Flutter'),
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _confirmReset(
      BuildContext context, FlashcardProvider provider) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Reset Database',
      message:
          'This will delete ALL your flashcards and study progress, and restore the 30 sample cards. This action cannot be undone.',
      confirmLabel: 'Reset',
      cancelLabel: 'Cancel',
    );
    if (confirmed == true) {
      await provider.resetToDefaults();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Database reset to defaults.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

// ---------------------------------------------------------------------------
// Sub-widgets
// ---------------------------------------------------------------------------

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final FlashcardProvider provider;
  const _ThemeTile({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme Mode',
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_rounded),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_rounded),
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_rounded),
                label: Text('Dark'),
              ),
            ],
            selected: {provider.themeMode},
            onSelectionChanged: (modes) =>
                provider.setThemeMode(modes.first),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(label),
      trailing: Text(
        value,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      dense: true,
    );
  }
}
