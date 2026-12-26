import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/notes/note_name.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure_text.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';
import 'package:terminasks/ui/status_bar/failure_notice.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// What is asked of the notes, each one in the queue of what is saved. It is
/// heard once it is saved, and a refusal says why in the status bar.
class NoteActions {
  /// Creates the actions over the providers of the app.
  NoteActions(this._ref);

  final Ref _ref;

  bool _isAddingNote = false;

  /// Whether a new note is still on its way to the database. What asks for one
  /// is on the screen until then, and another would be left over.
  bool get isAddingNote => _isAddingNote;

  /// Creates a note in [folderId], or at the root without it.
  ///
  /// Gives its id, or null when it was refused.
  Future<String?> addNote({String? folderId}) async {
    final notes = _ref.read(notesRepositoryProvider);
    final note = NewNote(id: _ref.read(newIdProvider)());
    _isAddingNote = true;
    try {
      return await _write(
        () => notes.add(note, folderId: folderId),
        sound: AppSound.create,
        saved: note.id,
        refused: null,
      );
    } finally {
      _isAddingNote = false;
    }
  }

  /// Creates a folder called [name].
  ///
  /// Gives its id, or null when it was refused.
  Future<String?> addFolder(String name) {
    final notes = _ref.read(notesRepositoryProvider);
    final id = _ref.read(newIdProvider)();
    final cleaned = cleanNoteName(name, whenEmpty: unnamedFolder);
    return _write(
      () => notes.addFolder(id: id, name: cleaned),
      sound: AppSound.create,
      saved: id,
      refused: null,
    );
  }

  /// Gives the folder [id] the name [name]. An empty one keeps the old.
  ///
  /// Gives false when it was refused.
  Future<bool> renameFolder(String id, String name) {
    final cleaned = cleanNoteName(name, whenEmpty: '');
    if (cleaned.isEmpty) {
      return Future.value(true);
    }
    final notes = _ref.read(notesRepositoryProvider);
    return _write(
      () => notes.renameFolder(id, name: cleaned),
      sound: AppSound.save,
      saved: true,
      refused: false,
    );
  }

  /// Takes the note [id] to the folder [folderId], or to the root without it.
  /// Gives false when it was refused.
  Future<bool> moveNote(String id, {required String? folderId}) {
    final notes = _ref.read(notesRepositoryProvider);
    return _write(
      () => notes.move(id, folderId: folderId),
      sound: AppSound.tick,
      saved: true,
      refused: false,
    );
  }

  /// Deletes the note [id], and what was written in it and is not saved yet.
  /// Gives false when it was refused, and then that still waits.
  Future<bool> deleteNote(String id) {
    final notes = _ref.read(notesRepositoryProvider);
    return _write(
      () async {
        await notes.delete(id);
        // Before its turn in the queue ends: the next one may be to save it.
        if (_ref.mounted) {
          _ref.read(noteWritesProvider.notifier).forget(id);
        }
      },
      sound: AppSound.delete,
      saved: true,
      refused: false,
    );
  }

  /// Deletes the folder [id], whose notes go to the root. Gives false when it
  /// was refused.
  Future<bool> deleteFolder(String id) {
    final notes = _ref.read(notesRepositoryProvider);
    return _write(
      () => notes.deleteFolder(id),
      sound: AppSound.delete,
      saved: true,
      refused: false,
    );
  }

  /// Runs [write] in the queue, plays [sound] and gives [saved], or gives
  /// [refused] when the database did not take it.
  Future<T> _write<T>(
    Future<void> Function() write, {
    required AppSound sound,
    required T saved,
    required T refused,
  }) async {
    final status = _ref.read(statusMessageProvider.notifier);
    try {
      await _ref.read(writeQueueProvider).run(write);
      if (_ref.mounted) {
        _ref.read(playSoundProvider)(sound);
      }
      return saved;
    } on WriteFailure catch (failure) {
      if (_ref.mounted) {
        status.showFailure(writeFailureText(failure));
      }
      return refused;
    }
  }
}
