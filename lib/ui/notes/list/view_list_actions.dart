import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/actions/note_actions.dart';
import 'package:terminasks/ui/notes/actions/note_actions_provider.dart';
import 'package:terminasks/ui/notes/focus/neighbour_place.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/folder_naming.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/panel/open_new_note.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// What the list on the screen does with what is asked of it. The focus moves
/// before a row leaves: what has it cannot leave the screen with it.
class ViewListActions implements NotesListActions {
  /// Creates the actions of the list at [_context].
  const ViewListActions(this._context, this._ref, this._naming);

  final BuildContext _context;
  final WidgetRef _ref;
  final FolderNaming _naming;

  NotesPanelNotifier get _panel => _ref.read(notesPanelProvider.notifier);

  NotesFocusState? get _focus => NotesFocus.maybeOf(_context);

  NoteBook get _book => _ref.read(lastBookProvider) ?? NoteBook.empty;

  @override
  void openNote(String id) {
    _ref.read(playSoundProvider)(AppSound.navigate);
    _panel.openNote(id);
  }

  @override
  void toggleFolder(String id) {
    final NotesPanelState(:foldedFolders, :prompt) = _ref.read(
      notesPanelProvider,
    );
    // Only a click finds the focus elsewhere: a key is pressed on the row.
    _focus?.give((spot: NotesSpot.folder, id: id), isQuiet: true);
    _panel.toggleFolder(id);
    // A question about a note that is hidden now is closed.
    if (!foldedFolders.contains(id) &&
        prompt is AskingAboutNote &&
        _book.find(prompt.id)?.folderId == id) {
      _panel.ask(null);
    }
  }

  @override
  void ask(NotesPrompt? prompt) => _panel.ask(prompt);

  @override
  void addNote({String? folderId}) {
    unawaited(openNewNote(_context, _ref, folderId: folderId));
  }

  @override
  void saveFolderName(String name) => unawaited(_naming.save(name));

  @override
  void deleteNote(String id) {
    unawaited(
      _delete((
        spot: NotesSpot.note,
        id: id,
      ), (actions) => actions.deleteNote(id)),
    );
  }

  @override
  void deleteFolder(String id) {
    unawaited(
      _delete((
        spot: NotesSpot.folder,
        id: id,
      ), (actions) => actions.deleteFolder(id)),
    );
  }

  /// Takes the focus to the neighbour of [row] and deletes it. A row that stays
  /// gets the focus back.
  Future<void> _delete(
    NotesPlace row,
    Future<bool> Function(NoteActions actions) delete,
  ) async {
    final focus = _focus;
    final next = neighbourPlace(
      _book,
      foldedFolders: _ref.read(notesPanelProvider).foldedFolders,
      place: row,
    );
    // First: closing the question sends the focus to who asked.
    _panel.ask(null);
    focus?.give(next);
    final isDeleted = await delete(_ref.read(noteActionsProvider));
    // Unless the person has taken the focus somewhere else.
    if (!isDeleted && _context.mounted && focus?.current == next) {
      focus?.give(row);
    }
  }
}
