import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/book/delete_folder_question.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/ui/notes/chip/notes_question.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/folder_actions.dart';
import 'package:terminasks/ui/notes/list/folder_actions_room.dart';
import 'package:terminasks/ui/notes/list/folder_row_content.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_row_button.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The line of a folder: its name, and how many notes it has or what can be
/// done with it.
///
/// A folder with notes is asked about below its name, and the place of its
/// buttons stays taken meanwhile.
class FolderRow extends StatelessWidget {
  /// Creates the row of [folder].
  const FolderRow({
    required this.folder,
    required this.noteCount,
    required this.isShut,
    required this.actions,
    required this.isAsking,
    super.key,
  });

  // The question below starts where the name does, 49 px into the row, less
  // the room it has before its own text.
  static const double _belowStart = 39;
  static const double _belowEnd = 8;

  /// The folder.
  final NoteFolder folder;

  /// How many notes it has.
  final int noteCount;

  /// Whether its notes are hidden.
  final bool isShut;

  /// What the row asks for.
  final NotesListActions actions;

  /// Whether it is being asked whether to delete the folder.
  final bool isAsking;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final asksBelow = isAsking && noteCount > 0;
    final question = NotesQuestion(
      key: const ValueKey('question'),
      id: folder.id,
      text: deleteFolderQuestion(noteCount),
      onConfirm: () => actions.deleteFolder(folder.id),
      onKeep: () => actions.ask(null),
    );
    return NotesRowFrame(
      id: folder.id,
      isAsking: isAsking,
      builder: (_, {required isLit, required isHovered}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: NotesFocusSpot(
                  place: (spot: NotesSpot.folder, id: folder.id),
                  builder: (_, focus) => NotesRowButton(
                    label: folder.name,
                    isExpanded: !isShut,
                    focusNode: focus,
                    onPressed: () => actions.toggleFolder(folder.id),
                    child: FolderRowContent(
                      name: folder.name,
                      count: isLit ? null : noteCount,
                      isShut: isShut,
                    ),
                  ),
                ),
              ),
              if (isAsking && !asksBelow)
                NotesMiddle(
                  room: NotesRowFrame.height,
                  height: SmallButton.height,
                  child: question,
                )
              else if (asksBelow)
                FolderActionsRoom(folderId: folder.id)
              else if (isLit)
                FolderActions(folder: folder, actions: actions),
            ],
          ),
          if (asksBelow)
            Padding(
              padding: EdgeInsets.only(
                left: metrics.snap(_belowStart),
                bottom: metrics.snap(_belowEnd),
              ),
              child: Align(alignment: Alignment.topRight, child: question),
            ),
        ],
      ),
    );
  }
}
