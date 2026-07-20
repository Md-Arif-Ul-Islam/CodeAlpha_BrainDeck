import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flashcard_provider.dart';
import 'study/study_dashboard_screen.dart';
import 'flashcard_list/flashcard_list_screen.dart';
import 'add_flashcard/add_flashcard_screen.dart';
import 'settings/settings_screen.dart';

/// The root scaffold that hosts the bottom navigation bar and switches
/// between the four main sections of the app.
class MainNavigationHolder extends StatefulWidget {
  const MainNavigationHolder({super.key});

  @override
  State<MainNavigationHolder> createState() => _MainNavigationHolderState();
}

class _MainNavigationHolderState extends State<MainNavigationHolder> {
  int _currentIndex = 0;

  // Keep screens alive between tab switches using IndexedStack
  static const List<Widget> _screens = [
    StudyDashboardScreen(),
    FlashcardListScreen(),
    AddFlashcardScreen(),
    SettingsScreen(),
  ];

  void _onTap(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlashcardProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTap,
        backgroundColor: theme.colorScheme.surface,
        indicatorColor: theme.colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school_rounded),
            label: 'Study',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${provider.totalCards}'),
              child: const Icon(Icons.style_outlined),
            ),
            selectedIcon: Badge(
              label: Text('${provider.totalCards}'),
              child: const Icon(Icons.style_rounded),
            ),
            label: 'Cards',
          ),
          const NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Add',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
