import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/actions/note_actions_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/focus/place_after.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/page/note_page_actions.dart';
import 'package:terminasks/ui/notes/state/last_book_provider.dart';
import 'package:terminasks/ui/notes/state/note_writes_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/text/note_text_view.dart';

/// What the page on the screen does with what is asked of it.
class ViewPageActions implements NotePageActions {
  /// Creates the actions of the page of the note [_id], at [_context], whose
  /// text is the one of [_text].
  const ViewPageActions(
    this._context,
    this._ref,
    this._id, {
    required this._text,
  });

  final BuildContext _context;
  final WidgetRef _ref;
  final String _id;
  final GlobalKey<NoteTextViewState> _text;

  @override
  void changeTitle(String title) {
    _ref.read(noteWritesProvider.notifier).change(_id, title: title);
  }

  // The field where the text is written is still to come.
  @override
  void write() {}

  @override
  void read() => _text.currentState?.read();

  @override
  void move(String? folderId) {
    unawaited(_ref.read(noteActionsProvider).moveNote(_id, folderId: folderId));
  }

  @override
  void ask({required bool isAsking}) {
    _ref
        .read(notesPanelProvider.notifier)
        .ask(isAsking ? const AskingAboutOpenNote() : null);
  }

  @override
  void delete() => unawaited(_delete());

  /// Asks for the focus on the first row of the list, which comes when the note
  /// leaves the book, and deletes the note. A note that stays gets it back.
  Future<void> _delete() async {
    final focus = NotesFocus.maybeOf(_context);
    final book = _ref.read(lastBookProvider) ?? NoteBook.empty;
    final next = firstRowOf(book, without: _id);
    // First: closing the question sends the focus to who asked.
    ask(isAsking: false);
    focus?.give(next);
    final isDeleted = await _ref.read(noteActionsProvider).deleteNote(_id);
    // Unless the person has taken the focus somewhere else.
    if (!isDeleted && _context.mounted && focus?.awaited.value == next) {
      focus?.give((spot: NotesSpot.deleteOpenNote, id: null));
    }
  }
}
