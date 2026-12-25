import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/list/notes_empty.dart';
import 'package:terminasks/ui/notes/list/notes_entries.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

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

  static const double _above = 6;
  static const double _side = 10;
  static const double _below = 16;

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
    final metrics = TerminalTheme.of(context).metrics;
    final isNamingNew = switch (prompt) {
      NamingFolder(id: null) => true,
      _ => false,
    };
    return KeyedSubtree(
      key: const ValueKey('list'),
      child: TerminalScrollArea(
        controller: controller,
        padding: EdgeInsets.fromLTRB(
          metrics.snap(_side),
          metrics.snap(_above),
          metrics.snap(_side),
          metrics.snap(_below),
        ),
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
      ),
    );
  }
}
