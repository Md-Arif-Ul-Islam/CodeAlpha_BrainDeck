/// Model representing a study session summary.
class StudySession {
  final int? id;
  final String startTime;
  final String? endTime;
  final int cardsViewed;
  final int cardsCompleted;

  const StudySession({
    this.id,
    required this.startTime,
    this.endTime,
    this.cardsViewed = 0,
    this.cardsCompleted = 0,
  });

  /// Creates a [StudySession] from a database map.
  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'] as int?,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String?,
      cardsViewed: map['cards_viewed'] as int? ?? 0,
      cardsCompleted: map['cards_completed'] as int? ?? 0,
    );
  }

  /// Converts this [StudySession] to a database map.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'start_time': startTime,
      'end_time': endTime,
      'cards_viewed': cardsViewed,
      'cards_completed': cardsCompleted,
    };
  }

  /// Duration of session (null if session is ongoing).
  Duration? get duration {
    if (endTime == null) return null;
    final start = DateTime.parse(startTime);
    final end = DateTime.parse(endTime!);
    return end.difference(start);
  }

  @override
  String toString() =>
      'StudySession(id: $id, cardsViewed: $cardsViewed, cardsCompleted: $cardsCompleted)';
}
