/// A folder of notes.
final class NoteFolder {
  /// Creates the folder with the values as they are.
  const NoteFolder({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  /// What tells this folder from the others, and never changes.
  final String id;

  /// The name in the list.
  final String name;

  /// When it was born.
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      other is NoteFolder &&
      other.id == id &&
      other.name == name &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, createdAt);

  @override
  String toString() => 'NoteFolder($id, $name)';
}
