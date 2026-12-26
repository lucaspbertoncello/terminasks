import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/chip/notes_question.dart';
import 'package:terminasks/ui/notes/focus/notes_focus.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/folder_actions.dart';
import 'package:terminasks/ui/notes/list/notes_row_actions.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';

/// The place of the buttons of a folder while it is asked about below its name:
/// as wide as they are, and it does nothing. Without it, the name would take
/// that room, and the second of two clicks on `excluir` would shut the folder.
class FolderActionsRoom extends StatelessWidget {
  /// Creates the place of the buttons of the folder [folderId].
  const FolderActionsRoom({required this.folderId, super.key});

  /// The folder asked about.
  final String folderId;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      // The press, out of `manter`, took the focus from it.
      onPointerUp: (_) =>
          NotesFocus.maybeOf(context)
              ?.give((spot: NotesSpot.keep, id: folderId), isQuiet: true),
      // Only their size: not seen, not heard, and out of Tab.
      child: const Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: NotesRowActions(
          children: [
            SmallButton(label: FolderActions.newNoteWord, onPressed: null),
            SmallButton(label: FolderActions.renameWord, onPressed: null),
            SmallButton(label: deleteWord, onPressed: null),
          ],
        ),
      ),
    );
  }
}
