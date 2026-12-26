import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A line of the list of hours: the hour and, at the right, how long the block
/// that ends there is.
class HourRow extends StatelessWidget {
  /// Creates the line of [time].
  const HourRow(
    this.time, {
    required this.length,
    required this.isChosen,
    required this.onPressed,
    super.key,
  });

  static const double _height = 26;

  /// How high each line is.
  static double heightIn(TerminalMetrics metrics) => metrics.snap(_height);

  /// The hour.
  final ClockTime time;

  /// How long the block is, as `1h30`; null when the list does not say it.
  final String? length;

  /// Whether it is the hour of the form.
  final bool isChosen;

  /// What a click does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final length = this.length;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: length == null ? '$time' : '$time, $length',
      isToggled: isChosen,
      // The arrows walk the list from the field.
      isFocusable: false,
      builder: (_, states) =>
          _Face(this, isHovered: states.contains(WidgetState.hovered)),
    );
  }
}

/// What is seen of an [HourRow]. Its colors change at once, as today.
class _Face extends StatelessWidget {
  const _Face(this.row, {required this.isHovered});

  static const double _side = 10;
  static const double _gap = 8;

  // From the top of the line to that of the hour.
  static const double _timeTop = 1;

  final HourRow row;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics, :typography) =
        TerminalTheme.of(context);
    final (ground, ink, lengthInk) = row.isChosen
        ? (colors.accent, colors.onAccent, tints.chosenLength)
        : isHovered
        ? (colors.bg3, colors.fg, colors.fg3)
        : (null, colors.fg2, colors.fg3);
    final weight = row.isChosen ? FontWeight.w600 : null;
    // The length comes down to stand on the row of the hour.
    final lengthTop =
        _timeTop +
        typography.rowOf(typography.body) -
        typography.rowOf(typography.small);
    return Container(
      height: HourRow.heightIn(metrics),
      padding: EdgeInsets.symmetric(horizontal: metrics.snap(_side)),
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(TerminalCorners.block),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(top: metrics.snap(_timeTop)),
            child: Text(
              '${row.time}',
              softWrap: false,
              style: typography.body.copyWith(color: ink, fontWeight: weight),
            ),
          ),
          SizedBox(width: metrics.snap(_gap)),
          const Spacer(),
          if (row.length case final length?)
            Padding(
              key: const ValueKey('length'),
              padding: EdgeInsets.only(top: metrics.snap(lengthTop)),
              child: WholeWidth(
                child: Text(
                  length,
                  softWrap: false,
                  style: typography.small.copyWith(
                    color: lengthInk,
                    fontWeight: weight,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
