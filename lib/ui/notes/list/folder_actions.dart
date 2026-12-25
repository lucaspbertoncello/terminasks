import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';
import 'package:terminasks/ui/notes/chip/notes_question.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/list/notes_row_actions.dart';

/// The small buttons of a folder: a note in it, its name and deleting it.
class FolderActions extends StatelessWidget {
  /// Creates the buttons of [folder].
  const FolderActions({required this.folder, required this.actions, super.key});

  static const String _newNote = '+ nota';
  static const String _rename = 'renomear';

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
        NotesChip(
          key: const ValueKey('action:newNote'),
          label: _newNote,
          semanticLabel: '$_newNoteLabel $name',
          onPressed: () => actions.addNote(folderId: id),
        ),
        NotesChip(
          key: const ValueKey('action:rename'),
          label: _rename,
          semanticLabel: '$_renameLabel $name',
          onPressed: () => actions.ask(NamingFolder(id: id)),
        ),
        NotesChip(
          key: const ValueKey('action:delete'),
          label: deleteWord,
          semanticLabel: '$_deleteLabel $name',
          kind: NotesChipKind.delete,
          onPressed: () => actions.ask(AskingAboutFolder(id)),
        ),
      ],
    );
  }
}
