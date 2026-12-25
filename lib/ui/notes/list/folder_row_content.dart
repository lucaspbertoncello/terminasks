import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/list/folder_caret.dart';
import 'package:terminasks/ui/notes/list/folder_count.dart';
import 'package:terminasks/ui/notes/list/folder_icon.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// What the button of a folder shows: the arrow, the drawing, the name and how
/// many notes it has.
class FolderRowContent extends StatelessWidget {
  /// Creates what the row of the folder [name] shows.
  const FolderRowContent({
    required this.name,
    required this.count,
    required this.isShut,
    super.key,
  });

  static const double _gap = 8;

  // Around the arrow, which stays 1 px lower when the folder is shut.
  static const double _caretStart = 1;
  static const double _caretEnd = 2;
  static const double _caretBelow = 2;

  /// The name of the folder.
  final String name;

  /// How many notes it has; null while the row shows its buttons or asks.
  final int? count;

  /// Whether its notes are hidden.
  final bool isShut;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final gap = SizedBox(width: metrics.snap(_gap));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotesMiddle(
          room: NotesRowFrame.height,
          // The room below lifts the arrow of an open folder by 1 px.
          height: FolderCaret.side + (isShut ? 0 : _caretBelow),
          child: Padding(
            padding: EdgeInsets.only(
              left: metrics.snap(_caretStart),
              right: metrics.snap(_caretEnd),
            ),
            child: FolderCaret(isShut: isShut),
          ),
        ),
        gap,
        const NotesMiddle(
          room: NotesRowFrame.height,
          height: TerminalGlyph.iconSide,
          child: FolderIcon(),
        ),
        gap,
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: NotesMiddle(
              room: NotesRowFrame.height,
              height: TerminalTypography.bodyLine,
              child: WholeWidth(
                key: const ValueKey('name'),
                child: Text(
                  name,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.fg,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (count case final count?) ...[
          gap,
          NotesMiddle(
            room: NotesRowFrame.height,
            height: FolderCount.height,
            child: FolderCount(count),
          ),
        ],
      ],
    );
  }
}
