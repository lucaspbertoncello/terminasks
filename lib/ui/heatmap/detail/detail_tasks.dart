import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/heatmap/detail/detail_mark.dart';
import 'package:terminasks/ui/shared/title/title_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The tasks of one day, each with whether it is done.
class DetailTasks extends StatelessWidget {
  /// Creates the list of [tasks].
  const DetailTasks({required this.tasks, super.key});

  /// What the day has; with nothing, it is said.
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    if (tasks.isEmpty) {
      return Text(
        'nenhuma tarefa neste dia.',
        key: const ValueKey('nothing:1'),
        style: typography.small.copyWith(color: colors.fg),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, task) in tasks.indexed)
          _Line(key: ValueKey('task:$index'), task: task),
      ],
    );
  }
}

/// One task: its box and its title, which may take several lines.
class _Line extends StatelessWidget {
  const _Line({required this.task, super.key});

  static const double _gap = 10;

  final Task task;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final isDone = task.status == TaskStatus.done;
    return Semantics(
      container: true,
      label: '${isDone ? 'feita' : 'por fazer'}: ${task.title}',
      excludeSemantics: true,
      // The box is as high as the title.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DetailMark(key: const ValueKey('box'), isDone: isDone),
            SizedBox(width: metrics.snap(_gap)),
            Expanded(
              child: TitleText(
                task.title,
                style: typography.small.copyWith(
                  color: isDone ? colors.fg3 : colors.fg,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
