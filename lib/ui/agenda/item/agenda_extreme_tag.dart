import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The `!extreme` before the title of an extreme task in the agenda. The screen
/// reader does not hear it: the label of the task says it.
///
/// It takes the width of its letters, with the fraction, and only its ground is
/// painted on whole pixels: in today's app the title after it starts at a
/// fraction too, and a tag rounded to whole pixels would take from a narrow
/// title more than it has to spare.
class AgendaExtremeTag extends StatelessWidget {
  /// Creates the tag, which is only the `!` with [isMarkOnly].
  const AgendaExtremeTag({
    required this.isDone,
    this.isMarkOnly = false,
    super.key,
  });

  static const double _height = 18;
  static const double _sides = 5;

  /// Whether the task is done, which takes the color of the tag away.
  final bool isDone;

  /// Whether there is room for the `!` only.
  final bool isMarkOnly;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _WholeGround(
          color: isDone ? colors.fg3 : colors.hot,
          metrics: metrics,
        ),
        child: Container(
          height: metrics.snap(_height),
          padding: EdgeInsets.symmetric(horizontal: metrics.snap(_sides)),
          child: Text(
            isMarkOnly ? '!' : TaskPriority.extreme.tag,
            softWrap: false,
            style: typography.block.copyWith(
              fontWeight: FontWeight.w700,
              color: isDone ? colors.bg2 : colors.onHot,
            ),
          ),
        ),
      ),
    );
  }
}

/// The ground of the tag, ending on the whole pixel nearest to its width.
class _WholeGround extends CustomPainter {
  const _WholeGround({required this.color, required this.metrics});

  final Color color;
  final TerminalMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & Size(metrics.snap(size.width), size.height),
        const Radius.circular(TerminalCorners.tag),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_WholeGround oldDelegate) {
    return color != oldDelegate.color || metrics != oldDelegate.metrics;
  }
}
