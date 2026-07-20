import 'package:flutter/material.dart';

import '../database/sqlite_helper.dart';
import '../models/category.dart';
import '../models/flashcard.dart';
import '../models/study_session.dart';

/// Central state provider for the Flashcard Quiz App.
///
/// Manages:
///   - flashcard list + filtering/searching
///   - category list
///   - study session lifecycle
///   - theme mode (light / dark)
///   - aggregate statistics
class FlashcardProvider extends ChangeNotifier {
  final SqliteHelper _db;

  FlashcardProvider(this._db);

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  // All flashcards (possibly filtered)
  List<Flashcard> _flashcards = [];
  List<Flashcard> get flashcards => List.unmodifiable(_flashcards);

  // Full list (unfiltered), used for stats
  List<Flashcard> _allFlashcards = [];
  List<Flashcard> get allFlashcards => List.unmodifiable(_allFlashcards);

  // Category list
  List<FlashcardCategory> _categories = [];
  List<FlashcardCategory> get categories => List.unmodifiable(_categories);

  // Filtering
  int? _selectedCategoryId;
  int? get selectedCategoryId => _selectedCategoryId;

  String _selectedDifficulty = '';
  String get selectedDifficulty => _selectedDifficulty;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  // Study session
  int? _activeSessionId;
  int _sessionCardsViewed = 0;
  int _sessionCardsCompleted = 0;

  int get sessionCardsViewed => _sessionCardsViewed;
  int get sessionCardsCompleted => _sessionCardsCompleted;

  // Recent sessions
  List<StudySession> _recentSessions = [];
  List<StudySession> get recentSessions => List.unmodifiable(_recentSessions);

  // Aggregate stats
  Map<String, int> _stats = {};
  Map<String, int> get stats => Map.unmodifiable(_stats);

  // Theme
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  // Loading flag
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Error message
  String? _error;
  String? get error => _error;

  // ---------------------------------------------------------------------------
  // Initialisation
  // ---------------------------------------------------------------------------

  /// Must be called once after the provider is created.
  Future<void> initialize() async {
    _setLoading(true);
    try {
      await _loadCategories();
      await _loadFlashcards();
      await _loadStats();
    } catch (e) {
      _error = 'Failed to initialise database: $e';
    } finally {
      _setLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // Internal loaders
  // ---------------------------------------------------------------------------

  Future<void> _loadCategories() async {
    _categories = await _db.getCategories();
  }

  Future<void> _loadFlashcards() async {
    _allFlashcards = await _db.getFlashcards();
    _flashcards = await _db.getFlashcards(
      categoryId: _selectedCategoryId,
      difficulty: _selectedDifficulty.isEmpty ? null : _selectedDifficulty,
      searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
    );
  }

  Future<void> _loadStats() async {
    _stats = await _db.getAggregateStats();
    _recentSessions = await _db.getStudySessions(limit: 5);
  }

  // ---------------------------------------------------------------------------
  // Filtering & Search
  // ---------------------------------------------------------------------------

  /// Filters by category. Pass null to show all.
  Future<void> setCategory(int? categoryId) async {
    _selectedCategoryId = categoryId;
    await _loadFlashcards();
    notifyListeners();
  }

  /// Filters by difficulty level. Pass empty string to show all.
  Future<void> setDifficulty(String difficulty) async {
    _selectedDifficulty = difficulty;
    await _loadFlashcards();
    notifyListeners();
  }

  /// Live search by question / answer / category.
  Future<void> search(String query) async {
    _searchQuery = query;
    await _loadFlashcards();
    notifyListeners();
  }

  /// Clears all active filters.
  Future<void> clearFilters() async {
    _selectedCategoryId = null;
    _selectedDifficulty = '';
    _searchQuery = '';
    await _loadFlashcards();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Flashcard CRUD
  // ---------------------------------------------------------------------------

  /// Adds a new flashcard to the database and refreshes the list.
  Future<void> addFlashcard({
    required String question,
    required String answer,
    int? categoryId,
    String difficulty = 'Easy',
  }) async {
    final card = Flashcard(
      question: question.trim(),
      answer: answer.trim(),
      categoryId: categoryId,
      difficulty: difficulty,
      createdAt: DateTime.now().toIso8601String(),
    );
    await _db.insertFlashcard(card);
    await _loadFlashcards();
    notifyListeners();
  }

  /// Updates an existing flashcard and refreshes the list.
  Future<void> updateFlashcard(Flashcard updated) async {
    await _db.updateFlashcard(updated);
    await _loadFlashcards();
    notifyListeners();
  }

  /// Deletes a flashcard and refreshes the list.
  Future<void> deleteFlashcard(int id) async {
    await _db.deleteFlashcard(id);
    await _loadFlashcards();
    notifyListeners();
  }

  /// Adds a new category (if not already present) and refreshes.
  Future<FlashcardCategory?> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final id = await _db.insertCategory(FlashcardCategory(name: trimmed));
    await _loadCategories();
    notifyListeners();
    try {
      return _categories.firstWhere(
        (c) => c.id == id,
        orElse: () => _categories.firstWhere((c) => c.name == trimmed),
      );
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Study session lifecycle
  // ---------------------------------------------------------------------------

  /// Begins a new study session.
  Future<void> startStudySession() async {
    _activeSessionId = await _db.startStudySession();
    _sessionCardsViewed = 0;
    _sessionCardsCompleted = 0;
    notifyListeners();
  }

  /// Records that the user viewed a card during the active session.
  Future<void> recordViewed(int flashcardId) async {
    _sessionCardsViewed++;
    await _db.recordCardViewed(flashcardId);
    notifyListeners();
  }

  /// Records that the user marked a card as "Got it right".
  Future<void> recordCompleted(int flashcardId) async {
    _sessionCardsCompleted++;
    await _db.recordCardCompleted(flashcardId);
    notifyListeners();
  }

  /// Ends the active study session and refreshes stats.
  Future<void> endStudySession() async {
    if (_activeSessionId != null) {
      await _db.endStudySession(
        _activeSessionId!,
        _sessionCardsViewed,
        _sessionCardsCompleted,
      );
      _activeSessionId = null;
    }
    await _loadStats();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Theme
  // ---------------------------------------------------------------------------

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Reset
  // ---------------------------------------------------------------------------

  /// Resets the database to factory defaults and refreshes all state.
  Future<void> resetToDefaults() async {
    _setLoading(true);
    try {
      await _db.resetToDefaults();
      _selectedCategoryId = null;
      _selectedDifficulty = '';
      _searchQuery = '';
      await _loadCategories();
      await _loadFlashcards();
      await _loadStats();
    } catch (e) {
      _error = 'Reset failed: $e';
    } finally {
      _setLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Returns the category name for a given id, or empty string.
  String categoryNameById(int? id) {
    if (id == null) return '';
    try {
      return _categories.firstWhere((c) => c.id == id).name;
    } catch (_) {
      return '';
    }
  }

  /// Total card count across all categories.
  int get totalCards => _allFlashcards.length;

  /// Count of cards per difficulty.
  Map<String, int> get cardsByDifficulty {
    final Map<String, int> result = {'Easy': 0, 'Medium': 0, 'Hard': 0};
    for (final card in _allFlashcards) {
      result[card.difficulty] = (result[card.difficulty] ?? 0) + 1;
    }
    return result;
  }
}
