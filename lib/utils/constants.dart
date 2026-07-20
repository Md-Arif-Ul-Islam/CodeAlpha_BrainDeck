import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// App-wide constants
// ---------------------------------------------------------------------------

/// Application name displayed in headers.
const String kAppName = 'BrainDeck';

/// Supported difficulty levels for flashcards.
const List<String> kDifficultyLevels = ['Easy', 'Medium', 'Hard'];

/// Default predefined category names (also seeded in the database).
const List<String> kDefaultCategories = [
  'Mathematics',
  'Science',
  'History',
  'Geography',
  'Programming',
  'English',
  'General Knowledge',
];

/// Difficulty colour mapping used in badges and chips.
const Map<String, Color> kDifficultyColors = {
  'Easy': Color(0xFF4CAF50),   // green
  'Medium': Color(0xFFFF9800), // orange
  'Hard': Color(0xFFF44336),   // red
};

/// Card flip animation duration.
const Duration kFlipDuration = Duration(milliseconds: 500);

/// Standard content padding for screens.
const EdgeInsets kScreenPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

/// Standard card border radius.
const double kCardRadius = 20.0;

/// Standard button height.
const double kButtonHeight = 52.0;
