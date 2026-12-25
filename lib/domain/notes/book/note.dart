/// A note of the list: everything but its text.
final class Note {
  /// Creates the note with the values as they are.
  const Note({
    required this.id,
    required this.title,
    required this.folderId,
    required this.createdAt,
    required this.changedAt,
  });

  /// What tells this note from the others, and never changes.
  final String id;

  /// The name in the list.
  final String title;

  /// The folder it is in; null at the root.
  final String? folderId;

  /// When it was born.
  final DateTime createdAt;

  /// When its title or its text last changed.
  final DateTime changedAt;

  @override
  bool operator ==(Object other) =>
      other is Note &&
      other.id == id &&
      other.title == title &&
      other.folderId == folderId &&
      other.createdAt == createdAt &&
      other.changedAt == changedAt;

  @override
  int get hashCode => Object.hash(id, title, folderId, createdAt, changedAt);

  @override
  String toString() => 'Note($id, $title, in: $folderId, $changedAt)';
}
