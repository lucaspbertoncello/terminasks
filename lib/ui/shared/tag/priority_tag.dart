import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The tag of a priority, as `!alta`: a block when it is extreme, and only text
/// in its color when it is another.
class PriorityTag extends StatelessWidget {
  /// Creates the tag of [priority].
  const PriorityTag(this.priority, {required this.isDone, super.key});

  // Of the block of an extreme.
  static const double _padding = 6;

  /// The priority that is written.
  final TaskPriority priority;

  /// Whether it is on a task that was done, where an extreme turns grey.
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final isBlock = priority == TaskPriority.extreme;
    final ink = switch (priority) {
      TaskPriority.low => colors.fg3,
      TaskPriority.medium => colors.yellow,
      TaskPriority.high => colors.orange,
      TaskPriority.extreme => isDone ? colors.bg2 : colors.onHot,
    };
    final text = WholeWidth(
      child: Text(
        priority.tag,
        softWrap: false,
        style: typography.small.copyWith(
          color: ink,
          fontWeight: isBlock ? FontWeight.w700 : null,
        ),
      ),
    );
    if (!isBlock) {
      return text;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDone ? colors.fg3 : colors.hot,
        borderRadius: BorderRadius.circular(TerminalCorners.tag),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: metrics.snap(_padding)),
        child: text,
      ),
    );
  }
}
