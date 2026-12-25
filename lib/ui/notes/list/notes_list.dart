import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/list/notes_empty.dart';
import 'package:terminasks/ui/notes/list/notes_entries.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_list_area.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';

/// The folders and the notes of [book]. It draws and asks [actions] for what
/// the person does.
class NotesList extends StatelessWidget {
  /// Creates the list, which takes all the room it is given.
  const NotesList({
    required this.book,
    required this.foldedFolders,
    required this.prompt,
    required this.today,
    required this.actions,
    required this.controller,
    super.key,
  });

  /// The notes and the folders.
  final NoteBook book;

  /// The ids of the folders that hide their notes.
  final Set<String> foldedFolders;

  /// What waits for a name or an answer.
  final NotesPrompt? prompt;

  /// The day it is.
  final Day today;

  /// What the list asks for.
  final NotesListActions actions;

  /// Who scrolls the list.
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final isNamingNew = switch (prompt) {
      NamingFolder(id: null) => true,
      _ => false,
    };
    return NotesListArea(
      controller: controller,
      child: book.isEmpty && !isNamingNew
          ? const NotesEmpty()
          : NotesEntries(
              book: book,
              foldedFolders: foldedFolders,
              isNamingNew: isNamingNew,
              prompt: prompt,
              today: today,
              actions: actions,
            ),
    );
  }
}
