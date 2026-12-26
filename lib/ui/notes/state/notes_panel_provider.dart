import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/close_filter_list.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';

/// What the panel of the notes shows. It lives as long as the app: closed, the
/// panel keeps the open note and the folded folders for the next time.
final NotifierProvider<NotesPanelNotifier, NotesPanelState> notesPanelProvider =
    NotifierProvider(NotesPanelNotifier.new);

/// Opens and closes the panel, and changes what it shows.
class NotesPanelNotifier extends Notifier<NotesPanelState> {
  @override
  NotesPanelState build() => const NotesPanelState();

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

  /// Shows the note [id], in the panel that opens if it is closed.
  void openNote(String id) {
    if (!state.isOpen) {
      _makeRoom();
    }
    _show(noteId: id);
  }

  /// Goes from the note back to the list.
  void back() => _show(isOpen: state.isOpen);

  /// Shuts the folder [id] when it is open, and opens it when it is shut.
  void toggleFolder(String id) {
    final folded = state.foldedFolders;
    _fold(folded.contains(id) ? folded.difference({id}) : {...folded, id});
  }

  /// Shows the notes of the folder [id].
  void unfold(String id) => _fold(state.foldedFolders.difference({id}));

  /// Opens the field or the question [prompt], in place of the one that is open;
  /// null leaves none.
  void ask(NotesPrompt? prompt) {
    state = NotesPanelState(
      isOpen: state.isOpen,
      noteId: state.noteId,
      foldedFolders: state.foldedFolders,
      prompt: prompt,
    );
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
  void _show({bool isOpen = true, String? noteId}) {
    if (state.isOpen && (!isOpen || noteId != state.noteId)) {
      unawaited(ref.read(noteWritesProvider.notifier).flush());
    }
    state = NotesPanelState(
      isOpen: isOpen,
      noteId: noteId,
      foldedFolders: state.foldedFolders,
    );
  }

  void _fold(Set<String> folders) {
    state = NotesPanelState(
      isOpen: state.isOpen,
      noteId: state.noteId,
      foldedFolders: folders,
      prompt: state.prompt,
    );
  }
}
