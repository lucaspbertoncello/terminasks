import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The tag of a task that came from a routine: a loop and `fixa`.
class RoutineTag extends StatelessWidget {
  /// Creates the tag.
  const RoutineTag({required this.isDone, super.key});

  static const double _gap = 4;

  /// Whether it is on a task that was done, where it turns paler.
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final ink = isDone ? colors.fg3 : colors.fg2;
    final loopSide = metrics.snap(TerminalGlyph.loopSide);
    return TerminalTooltip(
      text: 'tarefa fixa: se repete sozinha',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.snap(_gap),
        children: [
          Padding(
            // In the middle of the line.
            padding: EdgeInsets.only(
              top: metrics.snap((TerminalTypography.smallLine - loopSide) / 2),
            ),
            child: TerminalGlyph(
              TerminalGlyphShape.loop,
              color: ink,
              key: const ValueKey('icon'),
            ),
          ),
          WholeWidth(
            child: Text(
              'fixa',
              softWrap: false,
              style: typography.small.copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
