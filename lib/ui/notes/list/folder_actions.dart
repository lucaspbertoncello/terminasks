import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/ui/notes/chip/notes_question.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/list/notes_row_actions.dart';
import 'package:terminasks/ui/shared/small_button/small_button.dart';

/// The small buttons of a folder: a note in it, its name and deleting it.
class FolderActions extends StatelessWidget {
  /// Creates the buttons of [folder].
  const FolderActions({required this.folder, required this.actions, super.key});

  /// What the button of a new note says.
  static const String newNoteWord = '+ nota';

  /// What the button of the name says.
  static const String renameWord = 'renomear';

  static const String _newNoteLabel = 'Nova nota em';
  static const String _renameLabel = 'Renomear a pasta';
  static const String _deleteLabel = 'Excluir a pasta';

  /// The folder.
  final NoteFolder folder;

  /// What the buttons ask for.
  final NotesListActions actions;

  @override
  Widget build(BuildContext context) {
    final NoteFolder(:id, :name) = folder;
    return NotesRowActions(
      children: [
        NotesFocusSpot(
          place: (spot: NotesSpot.addNoteIn, id: id),
          builder: (_, focus) => SmallButton(
            key: const ValueKey('action:newNote'),
            label: newNoteWord,
            semanticLabel: '$_newNoteLabel $name',
            focusNode: focus,
            onPressed: () => actions.addNote(folderId: id),
          ),
        ),
        NotesFocusSpot(
          place: (spot: NotesSpot.renameFolder, id: id),
          builder: (_, focus) => SmallButton(
            key: const ValueKey('action:rename'),
            label: renameWord,
            semanticLabel: '$_renameLabel $name',
            focusNode: focus,
            onPressed: () => actions.ask(NamingFolder(id: id)),
          ),
        ),
        NotesFocusSpot(
          place: (spot: NotesSpot.deleteFolder, id: id),
          builder: (_, focus) => SmallButton(
            key: const ValueKey('action:delete'),
            label: deleteWord,
            semanticLabel: '$_deleteLabel $name',
            kind: SmallButtonKind.delete,
            focusNode: focus,
            onPressed: () => actions.ask(AskingAboutFolder(id)),
          ),
        ),
      ],
    );
  }
}
