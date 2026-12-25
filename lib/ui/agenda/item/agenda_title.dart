import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The title of a task on a block or on a chip, struck when the task is done.
class AgendaTitle extends StatelessWidget {
  /// Creates the title [text] of a task whose item is made from the color
  /// [ink].
  const AgendaTitle(
    this.text, {
    required this.ink,
    required this.isDone,
    this.lines,
    super.key,
  });

  /// What the task is called.
  final String text;

  /// The color of the item.
  final Color ink;

  /// Whether the task is done.
  final bool isDone;

  /// How many lines it may have; null for one line that is filled.
  final int? lines;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :typography) = TerminalTheme.of(
      context,
    );
    final agenda = tints.agenda;
    return TitleText(
      text,
      maxLines: lines,
      splitsWords: false,
      fillsLine: lines == null,
      style: typography.block.copyWith(
        fontWeight: FontWeight.w500,
        color: isDone ? colors.fg3 : agenda.title(ink),
        decoration: isDone ? TextDecoration.lineThrough : null,
        decorationColor: isDone ? agenda.struckLine : null,
      ),
    );
  }
}
