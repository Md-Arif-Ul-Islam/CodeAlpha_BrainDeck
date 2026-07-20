/// Model representing a flashcard with question, answer, category and difficulty.
class Flashcard {
  final int? id;
  final String question;
  final String answer;
  final int? categoryId;
  final String categoryName; // denormalized for display convenience
  final String difficulty; // 'Easy', 'Medium', 'Hard'
  final String createdAt;

  // Optional study stats (from card_stats table)
  final int timesViewed;
  final int timesCompleted;
  final String? lastStudiedAt;

  const Flashcard({
    this.id,
    required this.question,
    required this.answer,
    this.categoryId,
    this.categoryName = '',
    this.difficulty = 'Easy',
    required this.createdAt,
    this.timesViewed = 0,
    this.timesCompleted = 0,
    this.lastStudiedAt,
  });

  /// Creates a [Flashcard] from a database map.
  /// Accepts a joined map that may include 'category_name' and stat fields.
  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'] as int?,
      question: map['question'] as String,
      answer: map['answer'] as String,
      categoryId: map['category_id'] as int?,
      categoryName: map['category_name'] as String? ?? '',
      difficulty: map['difficulty'] as String? ?? 'Easy',
      createdAt: map['created_at'] as String? ?? DateTime.now().toIso8601String(),
      timesViewed: map['times_viewed'] as int? ?? 0,
      timesCompleted: map['times_completed'] as int? ?? 0,
      lastStudiedAt: map['last_studied_at'] as String?,
    );
  }

  /// Converts this [Flashcard] to a map for the `flashcards` table (no stats).
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'question': question,
      'answer': answer,
      'category_id': categoryId,
      'difficulty': difficulty,
      'created_at': createdAt,
    };
  }

  /// Returns a copy of this flashcard with the given fields replaced.
  Flashcard copyWith({
    int? id,
    String? question,
    String? answer,
    int? categoryId,
    String? categoryName,
    String? difficulty,
    String? createdAt,
    int? timesViewed,
    int? timesCompleted,
    String? lastStudiedAt,
  }) {
    return Flashcard(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      difficulty: difficulty ?? this.difficulty,
      createdAt: createdAt ?? this.createdAt,
      timesViewed: timesViewed ?? this.timesViewed,
      timesCompleted: timesCompleted ?? this.timesCompleted,
      lastStudiedAt: lastStudiedAt ?? this.lastStudiedAt,
    );
  }

  @override
  String toString() =>
      'Flashcard(id: $id, question: $question, difficulty: $difficulty)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Flashcard && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
