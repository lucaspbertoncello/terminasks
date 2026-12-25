import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/due/check_mark.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/box_pop.dart';
import 'package:terminasks/ui/board/card/task_card_colors.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The box of a task, as `[x]`, which completes it or reopens it.
class TaskBox extends StatelessWidget {
  /// Creates the box of [task] as it stands at [now].
  const TaskBox({
    required this.task,
    required this.now,
    required this.pops,
    required this.onPressed,
    super.key,
  });

  /// The task that it completes.
  final Task task;

  /// The moment that tells whether the task is late.
  final DateTime now;

  /// How many times it popped: one more makes it pop.
  final int pops;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :motion, :typography) = TerminalTheme.of(
      context,
    );
    final isDone = task.status == TaskStatus.done;
    final cardColors = TaskCardColors(colors, dueKind(task, now: now));
    return Pressable(
      onPressed: onPressed,
      semanticLabel: '${isDone ? 'reabrir' : 'concluir'}: ${task.title}',
      isToggled: isDone,
      builder: (_, states) => AnimatedDefaultTextStyle(
        duration: motion.hover,
        curve: motion.soft,
        style: typography.body.copyWith(
          fontWeight: FontWeight.w600,
          color: cardColors.box(
            isHovered: states.contains(WidgetState.hovered),
          ),
        ),
        child: BoxPop(
          count: pops,
          child: WholeWidth(
            child: Text('[${checkMark(task, now: now)}]', softWrap: false),
          ),
        ),
      ),
    );
  }
}
