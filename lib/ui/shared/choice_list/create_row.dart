import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// What is in a line that creates, in a list that opens: a `+` in its box and
/// [label]. They take the ink of the line around them.
class CreateRow extends StatelessWidget {
  /// Creates the content that says [label], [gap] after the box.
  const CreateRow({required this.label, required this.gap, super.key});

  static const double _height = 30;

  /// How high the line is.
  static double heightIn(TerminalMetrics metrics) => metrics.snap(_height);

  static double _insetIn(TerminalMetrics metrics) {
    return metrics.snap(
      (heightIn(metrics) - metrics.snap(TerminalTypography.smallLine)) / 2,
    );
  }

  /// What the line creates, in one line of small text.
  final Widget label;

  /// Between the box and [label], which each list of today sets its own way.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Plus(),
        SizedBox(width: metrics.snap(gap)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: _insetIn(metrics)),
            child: label,
          ),
        ),
      ],
    );
  }
}

/// The `+` in its box, in the middle of the line.
class _Plus extends StatelessWidget {
  const _Plus();

  static const double _side = 16;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:tints, :metrics) = TerminalTheme.of(context);
    final height = CreateRow.heightIn(metrics);
    final side = metrics.snap(_side);
    final above = metrics.snap((height - side) / 2);
    return Padding(
      padding: EdgeInsets.only(top: above, bottom: height - side - above),
      child: Container(
        key: const ValueKey('plus'),
        width: side,
        height: side,
        decoration: BoxDecoration(
          border: Border.all(
            color: tints.createBorder,
            width: metrics.hairline,
          ),
          borderRadius: BorderRadius.circular(TerminalCorners.control),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              // On the row of the letters of the label, as today. The place is
              // counted from inside the border.
              top: CreateRow._insetIn(metrics) - above - metrics.hairline,
              child: const Text(
                '+',
                softWrap: false,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
