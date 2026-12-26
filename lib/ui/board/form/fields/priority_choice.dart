import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/form/fields/priority_option.dart';
import 'package:terminasks/ui/shared/radio/radio_row.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The priority of the task: one of four, as radio buttons of a terminal.
class PriorityChoice extends StatelessWidget {
  /// Creates the choice with [value] marked.
  const PriorityChoice({
    required this.value,
    required this.onChanged,
    super.key,
  });

  // Between two options, in characters.
  static const double _gap = 2.6;

  // What `( ) ` adds to the name of each one, in characters.
  static const int _mark = 4;

  /// The one that is chosen.
  final TaskPriority value;

  /// Hears the one that is chosen with the mouse or the arrows.
  final ValueChanged<TaskPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return RadioRow<TaskPriority>(
      values: TaskPriority.values,
      value: value,
      onChanged: onChanged,
      gaps: _gapsBefore(metrics),
      optionBuilder: (index, priority, focus) => PriorityOption(
        priority,
        key: ValueKey('priority:$index'),
        focusNode: focus,
      ),
    );
  }

  /// The room before each option, so that each one starts on the whole pixel
  /// nearest to where the browser puts it.
  List<double> _gapsBefore(TerminalMetrics metrics) {
    final gaps = <double>[];
    var (exact, taken) = (0.0, 0.0);
    for (final priority in TaskPriority.values) {
      final start = metrics.snap(exact);
      final width = (_mark + priority.label.length) * metrics.bodyCharacter;
      gaps.add(start - taken);
      taken = start + metrics.snap(width);
      exact += width + _gap * metrics.bodyCharacter;
    }
    return gaps;
  }
}
