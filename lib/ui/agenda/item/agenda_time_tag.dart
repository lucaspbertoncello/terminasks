import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/ui/agenda/item/span_hours.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The hours of a block that is being moved, at its foot. The screen reader
/// does not hear it: the label of the task says when it is.
class AgendaTimeTag extends StatelessWidget {
  /// Creates the hours of [span].
  const AgendaTimeTag({required this.span, super.key});

  static const double _height = 18;
  static const double _sides = 6;

  /// Where the block is being put.
  final DaySpan span;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return ExcludeSemantics(
      child: WholeWidth(
        child: Container(
          height: metrics.snap(_height),
          padding: EdgeInsets.symmetric(horizontal: metrics.snap(_sides)),
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(TerminalCorners.control),
          ),
          child: Text(
            spanHours(span),
            softWrap: false,
            style: typography.block.copyWith(
              fontWeight: FontWeight.w500,
              color: colors.fg,
            ),
          ),
        ),
      ),
    );
  }
}
