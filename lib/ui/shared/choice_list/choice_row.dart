import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/option_line/option_line.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A line of a `ChoiceList`: the mark and the name, cut with `…` in a room that
/// is too narrow.
class ChoiceRow extends StatelessWidget {
  /// Creates the line of the choice called [label].
  const ChoiceRow({
    required this.label,
    required this.isChosen,
    required this.focusNode,
    required this.onPressed,
    super.key,
  });

  static const double _height = 28;
  static const double _gap = 10;

  /// How high each line is.
  static double heightIn(TerminalMetrics metrics) => metrics.snap(_height);

  /// The name of the choice.
  final String label;

  /// Whether it is the chosen one.
  final bool isChosen;

  /// The focus of the line.
  final FocusNode focusNode;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    const line = TerminalTypography.bodyLine;
    const nameLine = TerminalTypography.smallLine;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      isChosen: isChosen,
      hasFocusRing: false,
      focusNode: focusNode,
      cornerRadius: TerminalCorners.control,
      builder: (_, states) => OptionLine(
        height: _height,
        isLit:
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused),
        isChosen: isChosen,
        // Unlike the list of a filter, today's changes at once.
        duration: Duration.zero,
        line: line,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WholeWidth(
              key: const ValueKey('box'),
              child: Text(
                isChosen ? '(•)' : '( )',
                softWrap: false,
                style: typography.spacedSmall.copyWith(
                  color: isChosen ? colors.accent : colors.fg3,
                ),
              ),
            ),
            SizedBox(width: metrics.snap(_gap)),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  top: metrics.snap((line - nameLine) / 2),
                ),
                child: Text(
                  label,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
