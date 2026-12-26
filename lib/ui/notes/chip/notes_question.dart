import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/chip/notes_chip.dart';
import 'package:terminasks/ui/notes/focus/notes_focus_spot.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/text/tall_small_text.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The word of the buttons that delete.
const String deleteWord = 'excluir';

/// A question and its two answers, 'excluir' and 'manter'.
///
/// In a room that is too narrow for one line, the question goes on in the next
/// ones, and the answers stay beside its first line.
class NotesQuestion extends StatelessWidget {
  /// Asks [text] about the folder or the note [id]; without it, about the open
  /// note.
  const NotesQuestion({
    required this.id,
    required this.text,
    required this.onConfirm,
    required this.onKeep,
    super.key,
  });

  static const double _start = 10;
  static const double _gap = 6;

  static const String _keep = 'manter';

  /// The folder or the note of the list it is about; null for the open note.
  final String? id;

  /// What is asked.
  final String text;

  /// What 'excluir' does.
  final VoidCallback onConfirm;

  /// What 'manter' does.
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final gap = SizedBox(width: metrics.snap(_gap));
    return Padding(
      padding: EdgeInsets.only(
        left: metrics.snap(_start),
        right: metrics.snap(_gap),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // Centered, a chip could start in the middle of a pixel.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: TallSmallText(
              child: WholeWidth(
                child: Text(
                  text,
                  style: theme.typography.small.copyWith(
                    color: theme.colors.fg2,
                  ),
                ),
              ),
            ),
          ),
          gap,
          NotesChip(
            key: const ValueKey('confirm'),
            label: deleteWord,
            kind: NotesChipKind.confirm,
            onPressed: onConfirm,
          ),
          gap,
          NotesFocusSpot(
            place: (spot: NotesSpot.keep, id: id),
            builder: (_, focus) => NotesChip(
              key: const ValueKey('keep'),
              label: _keep,
              focusNode: focus,
              onPressed: onKeep,
            ),
          ),
        ],
      ),
    );
  }
}
