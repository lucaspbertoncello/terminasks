import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/form/fields/priority_option.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The priority of the task: one of four, as radio buttons of a terminal.
class PriorityChoice extends StatefulWidget {
  /// Creates the choice with [value] marked.
  const PriorityChoice({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The one that is chosen.
  final TaskPriority value;

  /// Hears the one that is chosen with the mouse or the arrows.
  final ValueChanged<TaskPriority> onChanged;

  @override
  State<PriorityChoice> createState() => _PriorityChoiceState();
}

class _PriorityChoiceState extends State<PriorityChoice> {
  // Between two options, in characters.
  static const double _gap = 2.6;

  // What `( ) ` adds to the name of each one, in characters.
  static const int _mark = 4;

  final List<FocusNode> _focus = [
    for (final _ in TaskPriority.values) FocusNode(),
  ];

  @override
  void dispose() {
    for (final focus in _focus) {
      focus.dispose();
    }
    super.dispose();
  }

  void _letGo() {
    for (final focus in _focus) {
      if (focus.hasFocus) {
        focus.unfocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gaps = _gapsBefore(metrics);
    // As in a browser: a click anywhere else takes the focus away.
    return TapRegion(
      onTapOutside: (_) => _letGo(),
      child: RadioGroup<TaskPriority>(
        groupValue: widget.value,
        onChanged: (chosen) {
          if (chosen != null) {
            widget.onChanged(chosen);
          }
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, priority) in TaskPriority.values.indexed) ...[
              SizedBox(width: gaps[index]),
              PriorityOption(
                priority,
                key: ValueKey('priority:$index'),
                focusNode: _focus[index],
              ),
            ],
          ],
        ),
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
