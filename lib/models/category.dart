/// Model representing a flashcard category.
class FlashcardCategory {
  final int? id;
  final String name;

  const FlashcardCategory({this.id, required this.name});

  /// Creates a [FlashcardCategory] from a database map.
  factory FlashcardCategory.fromMap(Map<String, dynamic> map) {
    return FlashcardCategory(
      id: map['id'] as int?,
      name: map['name'] as String,
    );
  }

  /// Converts this [FlashcardCategory] to a database map.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
    };
  }

  @override
  String toString() => 'FlashcardCategory(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlashcardCategory &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
