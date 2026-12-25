import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/note_name.dart';
import 'package:terminasks/ui/notes/actions/note_actions_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

/// Saves the name written in the field of a folder, and closes the field only
/// when the book brings it: until then it stays as it is.
class FolderNaming {
  /// Creates it for the list at [_context].
  FolderNaming(this._context, this._ref);

  final BuildContext _context;
  final WidgetRef _ref;

  // There while a name is on its way, so that Enter again saves nothing.
  Object? _saving;

  // What the book has to bring for the field to close.
  ({String id, String name})? _awaited;

  /// Gives [text], cleaned, to the folder of the field that is open. With
  /// nothing left of it, the field closes and nothing is saved.
  Future<void> save(String text) async {
    final prompt = _ref.read(notesPanelProvider).prompt;
    if (prompt is! NamingFolder || _saving != null) {
      return;
    }
    final name = cleanNoteName(text, whenEmpty: '');
    if (name.isEmpty) {
      _ref.read(notesPanelProvider.notifier).ask(null);
      return;
    }
    final saving = _saving = Object();
    final id = await _write(prompt.id, name);
    // The list may be gone, or another field may be open by now.
    if (!_context.mounted || _saving != saving) {
      return;
    }
    if (id == null) {
      _saving = null;
      return;
    }
    _awaited = (id: id, name: name);
    follow(_ref.read(savedBookProvider).value);
  }

  /// Closes the field when [book] has the name that was saved.
  void follow(NoteBook? book) {
    final awaited = _awaited;
    if (awaited == null || book?.findFolder(awaited.id)?.name != awaited.name) {
      return;
    }
    final focus = NotesFocus.maybeOf(_context);
    final at = focus?.current;
    drop();
    _ref.read(notesPanelProvider.notifier).ask(null);
    // Closing a field sends the focus to who asked for it. Here it goes from
    // the field to the folder, or stays where the person took it.
    if (at != null) {
      focus?.give(
        at.spot == NotesSpot.folderName
            ? (spot: NotesSpot.folder, id: awaited.id)
            : at,
      );
    }
  }

  /// Forgets what is on its way: the field it came from is gone.
  void drop() {
    _saving = null;
    _awaited = null;
  }

  /// The id of the folder that got the [name], or null when it was refused.
  Future<String?> _write(String? id, String name) async {
    final actions = _ref.read(noteActionsProvider);
    if (id == null) {
      return actions.addFolder(name);
    }
    return await actions.renameFolder(id, name) ? id : null;
  }
}
