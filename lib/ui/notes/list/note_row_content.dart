import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/notes/list/notes_row_frame.dart';
import 'package:terminasks/ui/notes/middle/notes_middle.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/small_text/tall_small_text.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// What the button of a note shows: the drawing, the name and the date.
class NoteRowContent extends StatelessWidget {
  /// Creates what the row of the note [title] shows.
  const NoteRowContent({
    required this.title,
    required this.date,
    required this.isLit,
    required this.isHovered,
    super.key,
  });

  static const double _gap = 10;

  /// The name of the note.
  final String title;

  /// When it changed; null while the row shows its buttons in that place.
  final String? date;

  /// Whether the row is lit, which lights the name.
  final bool isLit;

  /// Whether the mouse is on the row, which lights the drawing too.
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final metrics = theme.metrics;
    final colors = theme.colors;
    final gap = SizedBox(width: metrics.snap(_gap));
    final ink = isHovered ? colors.fg2 : colors.fg3;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotesMiddle(
          room: NotesRowFrame.height,
          height: TerminalGlyph.iconSide,
          child: TweenAnimationBuilder(
            tween: ColorTween(end: ink),
            duration: theme.motion.option,
            curve: theme.motion.soft,
            builder: (_, color, _) => TerminalGlyph(
              TerminalGlyphShape.note,
              key: const ValueKey('icon'),
              color: color ?? ink,
            ),
          ),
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
                  title,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.copyWith(
                    color: isLit ? colors.fg : colors.fg2,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (date case final date?) ...[gap, _Date(date)],
      ],
    );
  }
}

/// The date of a note, at the end of its row.
class _Date extends StatelessWidget {
  const _Date(this.date);

  final String date;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return NotesMiddle(
      room: NotesRowFrame.height,
      height: TallSmallText.height,
      child: TallSmallText(
        key: const ValueKey('side'),
        child: WholeWidth(
          child: Text(
            date,
            softWrap: false,
            style: theme.typography.small.copyWith(color: theme.colors.fg3),
          ),
        ),
      ),
    );
  }
}
