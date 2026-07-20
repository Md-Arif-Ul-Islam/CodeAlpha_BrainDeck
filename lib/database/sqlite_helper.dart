import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/category.dart';
import '../models/flashcard.dart';
import '../models/study_session.dart';

/// Helper class for all SQLite database operations.
/// Uses sqflite_common_ffi on desktop platforms (Windows/Linux/macOS).
class SqliteHelper {
  static const String _dbName = 'flashcard_quiz.db';
  static const int _dbVersion = 1;

  // Table names
  static const String tableCategories = 'categories';
  static const String tableFlashcards = 'flashcards';
  static const String tableStudySessions = 'study_sessions';
  static const String tableCardStats = 'card_stats';

  Database? _database;

  /// Returns the singleton database instance, opening it if necessary.
  Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  /// Opens (or creates) the SQLite database.
  Future<Database> _openDatabase() async {
    // Initialise FFI for non-mobile platforms
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final Directory appDocDir = await getApplicationDocumentsDirectory();
    final String dbPath = join(appDocDir.path, _dbName);

    return openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onConfigure: (db) async {
        // Enable foreign key support
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  /// Creates all tables and seeds initial data on first launch.
  Future<void> _onCreate(Database db, int version) async {
    // Create categories table
    await db.execute('''
      CREATE TABLE $tableCategories (
        id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT    UNIQUE NOT NULL
      )
    ''');

    // Create flashcards table
    await db.execute('''
      CREATE TABLE $tableFlashcards (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        question    TEXT    NOT NULL,
        answer      TEXT    NOT NULL,
        category_id INTEGER,
        difficulty  TEXT    NOT NULL DEFAULT 'Easy',
        created_at  TEXT    NOT NULL,
        FOREIGN KEY(category_id) REFERENCES $tableCategories(id) ON DELETE SET NULL
      )
    ''');

    // Create study sessions table
    await db.execute('''
      CREATE TABLE $tableStudySessions (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        start_time      TEXT    NOT NULL,
        end_time        TEXT,
        cards_viewed    INTEGER DEFAULT 0,
        cards_completed INTEGER DEFAULT 0
      )
    ''');

    // Create per-card statistics table
    await db.execute('''
      CREATE TABLE $tableCardStats (
        flashcard_id     INTEGER PRIMARY KEY,
        times_viewed     INTEGER DEFAULT 0,
        times_completed  INTEGER DEFAULT 0,
        last_studied_at  TEXT,
        FOREIGN KEY(flashcard_id) REFERENCES $tableFlashcards(id) ON DELETE CASCADE
      )
    ''');

    // Seed default categories and flashcards
    await _seedData(db);
  }

  // ---------------------------------------------------------------------------
  // Seed Data (30 flashcards across 7 categories)
  // ---------------------------------------------------------------------------
  Future<void> _seedData(Database db) async {
    // Insert predefined categories
    final List<String> categories = [
      'Mathematics',
      'Science',
      'History',
      'Geography',
      'Programming',
      'English',
      'General Knowledge',
    ];

    final Map<String, int> catIds = {};
    for (final name in categories) {
      final id = await db.insert(tableCategories, {'name': name});
      catIds[name] = id;
    }

    final now = DateTime.now().toIso8601String();

    // 30 sample flashcards
    final List<Map<String, dynamic>> cards = [
      // Mathematics (5)
      {'question': 'What is the value of π (pi) to two decimal places?', 'answer': '3.14', 'category': 'Mathematics', 'difficulty': 'Easy'},
      {'question': 'What is the Pythagorean theorem?', 'answer': 'a² + b² = c², where c is the hypotenuse of a right triangle.', 'category': 'Mathematics', 'difficulty': 'Medium'},
      {'question': 'What is the derivative of sin(x)?', 'answer': 'cos(x)', 'category': 'Mathematics', 'difficulty': 'Medium'},
      {'question': 'What is the sum of all interior angles of a triangle?', 'answer': '180 degrees', 'category': 'Mathematics', 'difficulty': 'Easy'},
      {'question': 'What is the quadratic formula?', 'answer': 'x = (−b ± √(b²−4ac)) / 2a', 'category': 'Mathematics', 'difficulty': 'Hard'},

      // Science (5)
      {'question': 'What is the chemical formula for water?', 'answer': 'H₂O', 'category': 'Science', 'difficulty': 'Easy'},
      {'question': 'What is the speed of light in a vacuum?', 'answer': 'Approximately 299,792,458 meters per second (≈ 3 × 10⁸ m/s)', 'category': 'Science', 'difficulty': 'Medium'},
      {'question': 'What planet is known as the Red Planet?', 'answer': 'Mars', 'category': 'Science', 'difficulty': 'Easy'},
      {'question': "What is Newton's second law of motion?", 'answer': 'Force equals mass times acceleration (F = ma)', 'category': 'Science', 'difficulty': 'Medium'},
      {'question': 'What is the powerhouse of the cell?', 'answer': 'The mitochondria', 'category': 'Science', 'difficulty': 'Easy'},

      // History (5)
      {'question': 'In what year did World War II end?', 'answer': '1945', 'category': 'History', 'difficulty': 'Easy'},
      {'question': 'Who was the first President of the United States?', 'answer': 'George Washington', 'category': 'History', 'difficulty': 'Easy'},
      {'question': 'In what year did the French Revolution begin?', 'answer': '1789', 'category': 'History', 'difficulty': 'Medium'},
      {'question': 'What ancient wonder was located in Alexandria, Egypt?', 'answer': 'The Lighthouse of Alexandria', 'category': 'History', 'difficulty': 'Hard'},
      {'question': 'Who wrote the "Communist Manifesto"?', 'answer': 'Karl Marx and Friedrich Engels', 'category': 'History', 'difficulty': 'Medium'},

      // Geography (4)
      {'question': 'What is the capital of France?', 'answer': 'Paris', 'category': 'Geography', 'difficulty': 'Easy'},
      {'question': 'What is the longest river in the world?', 'answer': 'The Nile River (approximately 6,650 km long)', 'category': 'Geography', 'difficulty': 'Medium'},
      {'question': 'Which continent is the largest by area?', 'answer': 'Asia', 'category': 'Geography', 'difficulty': 'Easy'},
      {'question': 'What is the capital of Australia?', 'answer': 'Canberra', 'category': 'Geography', 'difficulty': 'Medium'},

      // Programming (5)
      {'question': 'What does HTML stand for?', 'answer': 'HyperText Markup Language', 'category': 'Programming', 'difficulty': 'Easy'},
      {'question': 'What is a "null pointer" in programming?', 'answer': 'A pointer that does not point to any valid memory address, often causing errors when dereferenced.', 'category': 'Programming', 'difficulty': 'Medium'},
      {'question': 'What is the time complexity of binary search?', 'answer': 'O(log n)', 'category': 'Programming', 'difficulty': 'Hard'},
      {'question': 'What does OOP stand for?', 'answer': 'Object-Oriented Programming', 'category': 'Programming', 'difficulty': 'Easy'},
      {'question': 'What is a REST API?', 'answer': 'A REpresentational State Transfer API that uses HTTP methods (GET, POST, PUT, DELETE) to communicate between client and server.', 'category': 'Programming', 'difficulty': 'Medium'},

      // English (3)
      {'question': 'What is a synonym for "happy"?', 'answer': 'Joyful, content, elated, cheerful', 'category': 'English', 'difficulty': 'Easy'},
      {'question': 'What is a metaphor?', 'answer': 'A figure of speech that describes one thing as if it were another, e.g., "Time is money."', 'category': 'English', 'difficulty': 'Medium'},
      {'question': 'What is the plural of "criterion"?', 'answer': 'Criteria', 'category': 'English', 'difficulty': 'Medium'},

      // General Knowledge (3)
      {'question': 'How many colors are in a rainbow?', 'answer': '7 (Red, Orange, Yellow, Green, Blue, Indigo, Violet)', 'category': 'General Knowledge', 'difficulty': 'Easy'},
      {'question': 'What is the currency of Japan?', 'answer': 'Japanese Yen (¥)', 'category': 'General Knowledge', 'difficulty': 'Easy'},
      {'question': 'How many sides does a hexagon have?', 'answer': '6', 'category': 'General Knowledge', 'difficulty': 'Easy'},
    ];

    for (final card in cards) {
      final catName = card['category'] as String;
      final catId = catIds[catName];
      final fcId = await db.insert(tableFlashcards, {
        'question': card['question'],
        'answer': card['answer'],
        'category_id': catId,
        'difficulty': card['difficulty'],
        'created_at': now,
      });
      // Initialise card stats row
      await db.insert(tableCardStats, {
        'flashcard_id': fcId,
        'times_viewed': 0,
        'times_completed': 0,
        'last_studied_at': null,
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Category CRUD
  // ---------------------------------------------------------------------------

  /// Returns all categories from the database.
  Future<List<FlashcardCategory>> getCategories() async {
    final db = await database;
    final maps = await db.query(tableCategories, orderBy: 'name ASC');
    return maps.map(FlashcardCategory.fromMap).toList();
  }

  /// Inserts a new category; returns the inserted row's id.
  Future<int> insertCategory(FlashcardCategory category) async {
    final db = await database;
    return db.insert(
      tableCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // ---------------------------------------------------------------------------
  // Flashcard CRUD
  // ---------------------------------------------------------------------------

  /// Returns all flashcards joined with their category name and stats.
  Future<List<Flashcard>> getFlashcards({
    int? categoryId,
    String? difficulty,
    String? searchQuery,
  }) async {
    final db = await database;

    final StringBuffer where = StringBuffer();
    final List<dynamic> whereArgs = [];

    if (categoryId != null) {
      where.write('f.category_id = ?');
      whereArgs.add(categoryId);
    }
    if (difficulty != null && difficulty.isNotEmpty) {
      if (where.isNotEmpty) where.write(' AND ');
      where.write('f.difficulty = ?');
      whereArgs.add(difficulty);
    }
    if (searchQuery != null && searchQuery.isNotEmpty) {
      if (where.isNotEmpty) where.write(' AND ');
      where.write('(f.question LIKE ? OR f.answer LIKE ? OR c.name LIKE ?)');
      final q = '%$searchQuery%';
      whereArgs.addAll([q, q, q]);
    }

    final String whereClause =
        where.isNotEmpty ? 'WHERE ${where.toString()}' : '';

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT
        f.id,
        f.question,
        f.answer,
        f.category_id,
        c.name AS category_name,
        f.difficulty,
        f.created_at,
        COALESCE(s.times_viewed, 0)    AS times_viewed,
        COALESCE(s.times_completed, 0) AS times_completed,
        s.last_studied_at
      FROM $tableFlashcards f
      LEFT JOIN $tableCategories  c ON c.id = f.category_id
      LEFT JOIN $tableCardStats   s ON s.flashcard_id = f.id
      $whereClause
      ORDER BY f.created_at DESC
    ''', whereArgs.isEmpty ? null : whereArgs);

    return maps.map(Flashcard.fromMap).toList();
  }

  /// Inserts a new flashcard and its stats row; returns the new id.
  Future<int> insertFlashcard(Flashcard flashcard) async {
    final db = await database;
    final id = await db.insert(tableFlashcards, flashcard.toMap());
    await db.insert(tableCardStats, {
      'flashcard_id': id,
      'times_viewed': 0,
      'times_completed': 0,
      'last_studied_at': null,
    });
    return id;
  }

  /// Updates an existing flashcard.
  Future<int> updateFlashcard(Flashcard flashcard) async {
    final db = await database;
    return db.update(
      tableFlashcards,
      flashcard.toMap(),
      where: 'id = ?',
      whereArgs: [flashcard.id],
    );
  }

  /// Deletes a flashcard by id (cascades to card_stats).
  Future<int> deleteFlashcard(int id) async {
    final db = await database;
    return db.delete(tableFlashcards, where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // Card Stats
  // ---------------------------------------------------------------------------

  /// Increments `times_viewed` and updates `last_studied_at`.
  Future<void> recordCardViewed(int flashcardId) async {
    final db = await database;
    await db.execute('''
      INSERT INTO $tableCardStats (flashcard_id, times_viewed, times_completed, last_studied_at)
      VALUES (?, 1, 0, ?)
      ON CONFLICT(flashcard_id) DO UPDATE SET
        times_viewed    = times_viewed + 1,
        last_studied_at = excluded.last_studied_at
    ''', [flashcardId, DateTime.now().toIso8601String()]);
  }

  /// Increments `times_completed` for a card the user marked as correct.
  Future<void> recordCardCompleted(int flashcardId) async {
    final db = await database;
    await db.execute('''
      INSERT INTO $tableCardStats (flashcard_id, times_viewed, times_completed, last_studied_at)
      VALUES (?, 1, 1, ?)
      ON CONFLICT(flashcard_id) DO UPDATE SET
        times_completed = times_completed + 1,
        last_studied_at = excluded.last_studied_at
    ''', [flashcardId, DateTime.now().toIso8601String()]);
  }

  // ---------------------------------------------------------------------------
  // Study Sessions
  // ---------------------------------------------------------------------------

  /// Starts a new study session and returns its id.
  Future<int> startStudySession() async {
    final db = await database;
    return db.insert(tableStudySessions, {
      'start_time': DateTime.now().toIso8601String(),
      'cards_viewed': 0,
      'cards_completed': 0,
    });
  }

  /// Finalises a study session with counts and end time.
  Future<void> endStudySession(int sessionId, int viewed, int completed) async {
    final db = await database;
    await db.update(
      tableStudySessions,
      {
        'end_time': DateTime.now().toIso8601String(),
        'cards_viewed': viewed,
        'cards_completed': completed,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  /// Returns the last [limit] study sessions ordered most-recent-first.
  Future<List<StudySession>> getStudySessions({int limit = 10}) async {
    final db = await database;
    final maps = await db.query(
      tableStudySessions,
      orderBy: 'start_time DESC',
      limit: limit,
    );
    return maps.map(StudySession.fromMap).toList();
  }

  /// Returns aggregate stats: total viewed, total completed, session count.
  Future<Map<String, int>> getAggregateStats() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT
        COALESCE(SUM(cards_viewed), 0)    AS total_viewed,
        COALESCE(SUM(cards_completed), 0) AS total_completed,
        COUNT(*)                          AS session_count
      FROM $tableStudySessions
    ''');
    if (result.isEmpty) {
      return {'total_viewed': 0, 'total_completed': 0, 'session_count': 0};
    }
    return {
      'total_viewed': result.first['total_viewed'] as int,
      'total_completed': result.first['total_completed'] as int,
      'session_count': result.first['session_count'] as int,
    };
  }

  /// Deletes all data and re-seeds defaults (used by Settings reset).
  Future<void> resetToDefaults() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tableCardStats);
      await txn.delete(tableStudySessions);
      await txn.delete(tableFlashcards);
      await txn.delete(tableCategories);
    });
    await _seedData(db);
  }

  /// Closes the database connection.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
