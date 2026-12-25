import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/list/folder_block.dart';
import 'package:terminasks/ui/notes/list/folder_name_row.dart';
import 'package:terminasks/ui/notes/list/note_row.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/list/notes_section.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The parts of the list, one above the other: the folders, then the loose
/// notes. A part is there only when it has something in it.
class NotesEntries extends StatelessWidget {
  /// Creates the parts of [book].
  const NotesEntries({
    required this.book,
    required this.foldedFolders,
    required this.isNamingNew,
    required this.prompt,
    required this.today,
    required this.actions,
    super.key,
  });

  static const String _folders = 'pastas';
  static const String _loose = 'soltas';
  static const String _onlyNotes = 'notas';

  static const double _afterNotes = 2;

  /// The notes and the folders.
  final NoteBook book;

  /// The ids of the folders that hide their notes.
  final Set<String> foldedFolders;

  /// Whether the name of a new folder is being written.
  final bool isNamingNew;

  /// What waits for a name or an answer.
  final NotesPrompt? prompt;

  /// The day it is.
  final Day today;

  /// What the rows ask for.
  final NotesListActions actions;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final hasFolders = book.folders.isNotEmpty || isNamingNew;
    final loose = book.loose;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasFolders) ...[
          const _Section(0, _folders),
          if (isNamingNew)
            FolderNameRow(
              key: const ValueKey('fresh'),
              name: '',
              actions: actions,
            ),
          for (final folder in book.folders)
            Padding(
              key: ValueKey('block:${folder.id}'),
              // The room after the notes of a folder. The part that comes
              // after the last one has its own room, which takes this one in.
              padding: EdgeInsets.only(
                bottom:
                    foldedFolders.contains(folder.id) ||
                        folder == book.folders.last && loose.isNotEmpty
                    ? 0
                    : metrics.snap(_afterNotes),
              ),
              child: FolderBlock(
                key: ValueKey('folder:${folder.id}'),
                folder: folder,
                notes: book.notesOf(folder.id),
                isShut: foldedFolders.contains(folder.id),
                prompt: prompt,
                today: today,
                actions: actions,
              ),
            ),
        ],
        if (loose.isNotEmpty) ...[
          _Section(hasFolders ? 1 : 0, hasFolders ? _loose : _onlyNotes),
          for (final note in loose)
            NoteRow(
              // The row keeps its state when another one goes.
              key: ValueKey('note:${note.id}'),
              note: note,
              today: today,
              actions: actions,
              prompt: prompt,
            ),
        ],
      ],
    );
  }
}

/// The title of the part number [index], with the room above it.
class _Section extends StatelessWidget {
  const _Section(this.index, this.label);

  static const double _above = 8;

  final int index;
  final String label;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Padding(
      padding: EdgeInsets.only(top: metrics.snap(_above)),
      child: NotesSection(label, key: ValueKey('section:$index')),
    );
  }
}
