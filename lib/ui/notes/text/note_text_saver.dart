import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';

/// Hands the text of an open note to be saved in a while.
final class NoteTextSaver {
  /// Creates it for the note [_noteId].
  NoteTextSaver(this._ref, this._noteId);

  // The last one that was read or handed.
  String? _body;

  final WidgetRef _ref;
  final String _noteId;

  /// Whether the note is still there: a click may come before the frame in
  /// which a deleted one leaves.
  bool get isInBook =>
      _ref.context.mounted &&
      _ref.read(lastBookProvider)?.find(_noteId) != null;

  /// Hears that [body] is what is saved.
  void receive(String body) => _body = body;

  /// Saves [body], unless it is as it was: an address that came into sight does
  /// not change the note.
  void save(String body) {
    if (isInBook && body != _body) {
      _body = body;
      _ref.read(noteWritesProvider.notifier).change(_noteId, body: body);
    }
  }
}
