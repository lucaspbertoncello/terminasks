import 'package:terminasks/domain/notes/note_name.dart';

/// A note about to be born.
final class NewNote {
  /// Creates the note, with [title] cleaned and [body] as it is.
  NewNote({required this.id, String title = '', this.body = ''})
    : title = cleanNoteName(title, whenEmpty: untitledNote);

  /// With the title of the task as its first line, and the description below
  /// it.
  factory NewNote.ofTask({
    required String id,
    required String title,
    required String description,
  }) {
    final below = description.isEmpty ? '' : '$description\n';
    return NewNote(id: id, title: title, body: '\$ $title\n$below');
  }

  /// What tells this note from the others.
  final String id;

  /// The name in the list.
  final String title;

  /// The text, as it is saved.
  final String body;

  @override
  bool operator ==(Object other) =>
      other is NewNote &&
      other.id == id &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(id, title, body);

  @override
  String toString() => 'NewNote($id, $title, $body)';
}
