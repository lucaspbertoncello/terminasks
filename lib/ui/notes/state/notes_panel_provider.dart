import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/close_filter_list.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// What the panel of the notes shows. It lives as long as the app: closed, the
/// panel keeps the open note and the folded folders for the next time.
final NotifierProvider<NotesPanelNotifier, NotesPanelState> notesPanelProvider =
    NotifierProvider(NotesPanelNotifier.new);

/// Opens and closes the panel, which is heard, and changes what it shows. A note
/// that opens or goes is not heard here, but by who hears the click or the key.
class NotesPanelNotifier extends Notifier<NotesPanelState> {
  // The last book that was read.
  NoteBook? _book;

  @override
  NotesPanelState build() {
    // It keeps the book that was read when another cannot be: no note leaves for
    // that. It already has the new one for who hears this state change.
    ref.listen(lastBookProvider, fireImmediately: true, (_, book) {
      if (book != null) {
        _follow(book);
      }
    });
    return const NotesPanelState();
  }

  /// Opens the panel where it was. Already open, it stays as it is.
  void open() {
    if (state.isOpen) {
      return;
    }
    _makeRoom();
    _show(noteId: state.noteId);
  }

  /// Closes the panel, and what waits for a name or an answer in it.
  void close() => _show(isOpen: false, noteId: state.noteId);

  /// Closes the panel when it is open, and opens it when it is closed.
  void toggle() => state.isOpen ? close() : open();

  /// Shows the note [id], in the panel that opens if it is closed. The one
  /// that is already open is asked for again.
  void openNote(String id) {
    if (!state.isOpen) {
      _makeRoom();
    }
    _show(noteId: id, isNoteChosen: true, openings: state.openings + 1);
  }

  /// Goes from the note back to the list.
  void back() => _show(isOpen: state.isOpen);

  /// Shuts the folder [id] when it is open, and opens it when it is shut, which
  /// is heard.
  void toggleFolder(String id) {
    final folded = state.foldedFolders;
    _fold(folded.contains(id) ? folded.difference({id}) : {...folded, id});
    ref.read(playSoundProvider)(AppSound.tick);
  }

  /// Shows the notes of the folder [id].
  void unfold(String id) => _fold(state.foldedFolders.difference({id}));

  /// Opens the field or the question [prompt], in place of the one that is open;
  /// null leaves none.
  void ask(NotesPrompt? prompt) {
    state = NotesPanelState(
      isOpen: state.isOpen,
      noteId: state.noteId,
      isNoteChosen: state.isNoteChosen,
      foldedFolders: state.foldedFolders,
      prompt: prompt,
      openings: state.openings,
    );
  }

  /// Lets the open note go when it leaves the book, also with the panel closed.
  /// One that was not in it yet is still to come.
  void _follow(NoteBook book) {
    final before = _book;
    _book = book;
    if (before == null) {
      return;
    }
    if (state.noteId case final id?
        when before.find(id) != null && book.find(id) == null) {
      back();
    }
  }

  /// Closes what the panel would cover, or what a key would still answer. What
  /// was said of the saving the last time goes too.
  void _makeRoom() {
    closeFilterList(ref);
    if (ref.read(openLayerProvider) is DeleteQuestionLayer) {
      ref.read(openLayerProvider.notifier).finish();
    }
    ref.read(noteWritesProvider.notifier).clearStatus();
  }

  /// Another screen has nothing waiting for a name or an answer. What was
  /// written in the one that is left is saved at once.
  void _show({
    bool isOpen = true,
    String? noteId,
    bool isNoteChosen = false,
    int? openings,
  }) {
    final wasOpen = state.isOpen;
    if (wasOpen && (!isOpen || noteId != state.noteId)) {
      unawaited(ref.read(noteWritesProvider.notifier).flush());
    }
    state = NotesPanelState(
      isOpen: isOpen,
      noteId: noteId,
      isNoteChosen: isNoteChosen,
      foldedFolders: state.foldedFolders,
      openings: openings ?? state.openings,
    );
    if (isOpen != wasOpen) {
      ref.read(playSoundProvider)(isOpen ? AppSound.open : AppSound.close);
    }
  }

  void _fold(Set<String> folders) {
    state = NotesPanelState(
      isOpen: state.isOpen,
      noteId: state.noteId,
      isNoteChosen: state.isNoteChosen,
      foldedFolders: folders,
      prompt: state.prompt,
      openings: state.openings,
    );
  }
}
