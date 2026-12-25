import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/due_line.dart';
import 'package:terminasks/ui/board/card/skipped_fade.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/shared/tag/priority_tag.dart';
import 'package:terminasks/ui/shared/tag/routine_tag.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The priority of a task, its category, the tag of one that came from a
/// routine and the deadline, side by side, in as many lines as they need.
class TaskFacts extends StatelessWidget {
  /// Creates the facts of [task] at [now].
  const TaskFacts({
    required this.task,
    required this.category,
    required this.now,
    required this.isNarrow,
    super.key,
  });

  static const double _minHeight = 28;
  static const double _gap = 16;
  static const double _narrowGap = 12;
  static const double _lineGap = 4;

  /// The task they are about.
  final Task task;

  /// Its category, or null when it has none.
  final Category? category;

  /// The moment from which the distance to the deadline is counted.
  final DateTime now;

  /// Whether they are on a narrow card, closer to each other.
  final bool isNarrow;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final isDone = task.status == TaskStatus.done;
    final isSkipped = dueKind(task, now: now) == DueKind.skipped;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.snap(_minHeight)),
      child: Wrap(
        // A single line stays in the middle of the least height.
        runAlignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: metrics.snap(isNarrow ? _narrowGap : _gap),
        runSpacing: metrics.snap(_lineGap),
        children: [
          SkippedFade(
            isSkipped: isSkipped,
            child: PriorityTag(
              task.priority,
              isDone: isDone,
              key: const ValueKey('priority'),
            ),
          ),
          if (category case final category?)
            SkippedFade(
              isSkipped: isSkipped,
              child: _CategoryTag(category, key: const ValueKey('category')),
            ),
          if (task.isRoutine)
            RoutineTag(isDone: isDone, key: const ValueKey('routine')),
          DueLine(task: task, now: now),
        ],
      ),
    );
  }
}

/// The tag of a category, on one line.
class _CategoryTag extends StatelessWidget {
  const _CategoryTag(this.category, {super.key});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return WholeWidth(
      child: Text(
        categoryTag(category.name),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: typography.small.copyWith(
          color: categoryInk(category.color, colors),
        ),
      ),
    );
  }
}
