import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/notes/note_name.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';
import 'package:terminasks/ui/notes/state/note_write.dart';
import 'package:terminasks/ui/notes/state/note_writes_state.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// Writes over a note what is not null.
typedef _Write = Future<void> Function(
  String id, {
  String? title,
  String? body,
});

/// The saving of the notes. It lives as long as the app: what is not saved yet
/// outlives the page it was written in.
final NotifierProvider<NoteWritesNotifier, NoteWritesState> noteWritesProvider =
    NotifierProvider(NoteWritesNotifier.new);

/// Saves the notes while they are written, 700 ms after the last key.
///
/// What the database refuses stays here, and is tried again with the next
/// change of any note, or with the next [flush].
class NoteWritesNotifier extends Notifier<NoteWritesState> {
  static const Duration _pause = Duration(milliseconds: 700);

  final Map<String, NoteWrite> _waiting = {};

  // It runs since the last change, until what waits enters the queue.
  Timer? _timer;

  @override
  NoteWritesState build() {
    ref.onDispose(() => _timer?.cancel());
    return const NoteWritesState();
  }

  /// Takes what is now written in the note [id], to be saved in a while. What
  /// is null did not change.
  void change(String id, {String? title, String? body}) {
    if (title == null && body == null) {
      return;
    }
    final before = _waiting[id];
    _waiting[id] = (title: title ?? before?.title, body: body ?? before?.body);
    _timer?.cancel();
    _timer = Timer(_pause, () => unawaited(flush()));
    final titles = state.titles;
    _say(
      NoteSaveStatus.editing,
      titles: title == null ? titles : {...titles, id: title},
    );
  }

  /// What was written in the note [id], as it was typed, and is not saved yet.
  /// Null when nothing waits.
  NoteWrite? waiting(String id) => _waiting[id];

  /// Saves what waits, without waiting for the time: it enters the queue before
  /// this returns.
  ///
  /// Done when all of it was saved or refused. It is never an error.
  Future<void> flush() async {
    _timer?.cancel();
    if (_waiting.isEmpty) {
      return;
    }
    final queue = ref.read(writeQueueProvider);
    final notes = ref.read(notesRepositoryProvider);
    for (final id in _waiting.keys) {
      // The queue tells the log of what fails.
      queue.run(() => _save(id, notes.write)).ignore();
    }
    await queue.settled;
  }

  /// Drops what waits of the note [id], which was deleted: nothing of it is
  /// written any more, not even what is in the queue.
  ///
  /// Its title stays in the state, for as long as the book still has the note.
  void forget(String id) {
    _waiting.remove(id);
    if (_waiting.isEmpty) {
      _timer?.cancel();
      _say(NoteSaveStatus.none);
    }
  }

  /// Leaves nothing said, as the panel opens, but for a failure: its text still
  /// waits.
  void clearStatus() {
    if (state.status != NoteSaveStatus.failed) {
      _say(NoteSaveStatus.none);
    }
  }

  /// Writes what waits of the note [id] when its turn in the queue comes: what
  /// was written until then goes along, and a deleted note has nothing left.
  Future<void> _save(String id, _Write write) async {
    final given = _waiting[id];
    if (given == null) {
      return;
    }
    final (:title, :body) = given;
    try {
      await write(
        id,
        title: title == null
            ? null
            : cleanNoteName(title, whenEmpty: untitledNote),
        body: body,
      );
    } on Object {
      // With something newer on its way, it is the next save that speaks.
      final isNext = _timer?.isActive ?? false;
      if (_waiting[id] == given && !isNext) {
        _say(NoteSaveStatus.failed);
      }
      rethrow;
    }
    _drop(id, given);
  }

  /// Leaves waiting only what changed in the note [id] since [saved] was given
  /// to the database.
  void _drop(String id, NoteWrite saved) {
    final now = _waiting[id];
    if (now == null) {
      return;
    }
    final title = now.title == saved.title ? null : now.title;
    final body = now.body == saved.body ? null : now.body;
    if (title != null || body != null) {
      _waiting[id] = (title: title, body: body);
      return;
    }
    _waiting.remove(id);
    if (_waiting.isEmpty) {
      _timer?.cancel();
      _say(NoteSaveStatus.saved);
    }
  }

  /// Shows [status], and tells it to the screen reader when it is another one. A
  /// failure is also heard: no message of the status bar says it.
  void _say(NoteSaveStatus status, {Map<String, String>? titles}) {
    // A write may end after the app let the providers go.
    if (!ref.mounted) {
      return;
    }
    final isNews = status != state.status;
    state = NoteWritesState(status: status, titles: titles ?? state.titles);
    if (isNews && status != NoteSaveStatus.none) {
      ref.read(announceProvider)(status.text);
    }
    if (isNews && status == NoteSaveStatus.failed) {
      ref.read(playSoundProvider)(AppSound.error);
    }
  }
}
