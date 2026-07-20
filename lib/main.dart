import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database/sqlite_helper.dart';
import 'providers/flashcard_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise FFI for desktop platforms so sqflite works outside mobile.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Create the database helper and the provider.
  final dbHelper = SqliteHelper();
  final provider = FlashcardProvider(dbHelper);

  // Load initial data before the first frame.
  await provider.initialize();

  runApp(
    ChangeNotifierProvider<FlashcardProvider>.value(
      value: provider,
      child: const FlashcardQuizApp(),
    ),
  );
}

/// Root application widget.
class FlashcardQuizApp extends StatelessWidget {
  const FlashcardQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to theme mode changes from the provider.
    final themeMode = context.select<FlashcardProvider, ThemeMode>(
      (p) => p.themeMode,
    );

    return MaterialApp(
      title: 'BrainDeck',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
