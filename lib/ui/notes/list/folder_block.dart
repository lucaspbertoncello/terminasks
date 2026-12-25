import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/ui/notes/list/folder_name_row.dart';
import 'package:terminasks/ui/notes/list/folder_notes.dart';
import 'package:terminasks/ui/notes/list/folder_row.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';

/// A folder and, when it is open, the notes in it.
class FolderBlock extends StatelessWidget {
  /// Creates the block of [folder], with its [notes].
  const FolderBlock({
    required this.folder,
    required this.notes,
    required this.isShut,
    required this.prompt,
    required this.today,
    required this.actions,
    super.key,
  });

  /// The folder.
  final NoteFolder folder;

  /// Its notes, in order.
  final List<Note> notes;

  /// Whether its notes are hidden.
  final bool isShut;

  /// What waits for a name or an answer in the panel.
  final NotesPrompt? prompt;

  /// The day it is.
  final Day today;

  /// What the block asks for.
  final NotesListActions actions;

  @override
  Widget build(BuildContext context) {
    final isRenaming = switch (prompt) {
      NamingFolder(:final id) => id == folder.id,
      _ => false,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isRenaming)
          FolderNameRow(
            key: const ValueKey('row'),
            id: folder.id,
            name: folder.name,
            actions: actions,
          )
        else
          FolderRow(
            key: const ValueKey('row'),
            folder: folder,
            noteCount: notes.length,
            isShut: isShut,
            actions: actions,
            isAsking: switch (prompt) {
              AskingAboutFolder(:final id) => id == folder.id,
              _ => false,
            },
          ),
        if (!isShut)
          FolderNotes(
            notes: notes,
            prompt: prompt,
            today: today,
            actions: actions,
          ),
      ],
    );
  }
}
