import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/notes/note_name.dart';
import 'package:terminasks/domain/shared/names/compare_names.dart';

/// What puts two things of the same kind in the order of the screen.
typedef _Key = (String name, DateTime createdAt, String id);

/// The notes and the folders, in the order of the screen: by name, then by
/// creation, then by id.
final class NoteBook {
  /// Creates the book of [folders] and [notes], given in any order.
  factory NoteBook({
    required Iterable<NoteFolder> folders,
    required Iterable<Note> notes,
  }) {
    final inOrder = folders.toList()
      ..sort((a, b) => _compareKeys(_folderKey(a), _folderKey(b)));
    final sorted = notes.toList()
      ..sort((a, b) => _compareKeys(_noteKey(a), _noteKey(b)));
    final byFolder = {for (final folder in inOrder) folder.id: <Note>[]};
    final loose = <Note>[];
    for (final note in sorted) {
      (byFolder[note.folderId] ?? loose).add(note);
    }
    return NoteBook._(
      List.unmodifiable(inOrder),
      List.unmodifiable(sorted),
      List.unmodifiable(loose),
      {
        for (final MapEntry(:key, :value) in byFolder.entries)
          key: List.unmodifiable(value),
      },
    );
  }

  const NoteBook._(this.folders, this._notes, this.loose, this._byFolder);

  /// The book with nothing in it.
  static final NoteBook empty = NoteBook(folders: const [], notes: const []);

  /// The folders, by name.
  final List<NoteFolder> folders;

  /// The notes at the root, or in a folder that does not exist, by name.
  final List<Note> loose;

  final List<Note> _notes;
  final Map<String, List<Note>> _byFolder;

  /// The notes of the folder [folderId], by name.
  List<Note> notesOf(String folderId) => _byFolder[folderId] ?? const [];

  /// The note [id], or null.
  Note? find(String id) => _notes.where((note) => note.id == id).firstOrNull;

  /// The folder [id], or null.
  NoteFolder? findFolder(String id) {
    return folders.where((folder) => folder.id == id).firstOrNull;
  }

  /// Whether there are neither notes nor folders.
  bool get isEmpty => folders.isEmpty && _notes.isEmpty;

  /// Whether there is some note.
  bool get hasNotes => _notes.isNotEmpty;

  /// This book with the titles still being written, by note, cleaned.
  NoteBook withTitles(Map<String, String> typed) {
    return NoteBook(
      folders: folders,
      notes: [for (final note in _notes) _titled(note, typed[note.id])],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NoteBook &&
      _isSame(other.folders, folders) &&
      _isSame(other._notes, _notes);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(folders), Object.hashAll(_notes));

  @override
  String toString() => 'NoteBook($folders, $_notes)';
}

_Key _folderKey(NoteFolder folder) {
  return (folder.name, folder.createdAt, folder.id);
}

_Key _noteKey(Note note) => (note.title, note.createdAt, note.id);

int _compareKeys(_Key a, _Key b) {
  final byName = compareNames(a.$1, b.$1);
  if (byName != 0) {
    return byName;
  }
  final byCreation = a.$2.compareTo(b.$2);
  return byCreation != 0 ? byCreation : a.$3.compareTo(b.$3);
}

Note _titled(Note note, String? typed) {
  if (typed == null) {
    return note;
  }
  return Note(
    id: note.id,
    title: cleanNoteName(typed, whenEmpty: untitledNote),
    folderId: note.folderId,
    createdAt: note.createdAt,
    changedAt: note.changedAt,
  );
}

bool _isSame(List<Object> a, List<Object> b) {
  return a.length == b.length &&
      Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);
}
