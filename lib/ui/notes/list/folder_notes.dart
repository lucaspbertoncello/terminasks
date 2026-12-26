import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/ui/notes/list/note_row.dart';
import 'package:terminasks/ui/notes/list/notes_list_actions.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/shared/small_text/tall_small_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The notes of an open folder, moved in, with a line beside them.
class FolderNotes extends StatelessWidget {
  /// Creates the rows of [notes].
  const FolderNotes({
    required this.notes,
    required this.prompt,
    required this.today,
    required this.actions,
    super.key,
  });

  // Where the line is, and where the rows start.
  static const double _lineAt = 15;
  static const double _indent = 12;
  static const double _lineTop = 2;
  static const double _lineBottom = 10;

  /// The notes, in order.
  final List<Note> notes;

  /// What waits for a name or an answer in the panel.
  final NotesPrompt? prompt;

  /// The day it is.
  final Day today;

  /// What the rows ask for.
  final NotesListActions actions;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Padding(
      padding: EdgeInsets.only(left: metrics.snap(_lineAt)),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(left: metrics.snap(_indent)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (notes.isEmpty) const _Empty(),
                for (final note in notes)
                  NoteRow(
                    // The row keeps its state when another one goes.
                    key: ValueKey('note:${note.id}'),
                    note: note,
                    today: today,
                    actions: actions,
                    prompt: prompt,
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: metrics.snap(_lineTop),
            bottom: metrics.snap(_lineBottom),
            width: metrics.hairline,
            child: ColoredBox(color: theme.colors.line2),
          ),
        ],
      ),
    );
  }
}

/// What a folder without notes says.
class _Empty extends StatelessWidget {
  const _Empty();

  static const double _above = 7;
  static const double _side = 8;
  static const String _text = 'vazia';

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    return Padding(
      key: const ValueKey('none'),
      padding: EdgeInsets.symmetric(
        horizontal: metrics.snap(_side),
        vertical: metrics.snap(_above),
      ),
      child: TallSmallText(
        child: Text(
          _text,
          style: theme.typography.small.copyWith(color: theme.colors.fg3),
        ),
      ),
    );
  }
}
