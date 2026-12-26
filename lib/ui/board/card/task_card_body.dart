import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/move_button.dart';
import 'package:terminasks/ui/board/card/task_box.dart';
import 'package:terminasks/ui/board/card/task_facts.dart';
import 'package:terminasks/ui/board/card/task_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What is on a card, in three columns: the box, the text and the button. The
/// title and the description go over the button too, which stands beside the
/// facts.
///
/// The screen reader hears only the box and the button: whoever uses it says
/// the label of the card.
class TaskCardBody extends StatelessWidget {
  /// Creates what is on the card of [task] at [now].
  const TaskCardBody({
    required this.task,
    required this.category,
    required this.now,
    required this.isNarrow,
    required this.boxPops,
    required this.onToggle,
    required this.onMoveOn,
    required this.onReach,
    required this.onPressButton,
    super.key,
  });

  static const double _gap = 10;
  static const double _factsTop = 8;

  /// The task on the card.
  final Task task;

  /// Its category, or null when it has none.
  final Category? category;

  /// The moment that tells how it stands.
  final DateTime now;

  /// Whether its column is narrow.
  final bool isNarrow;

  /// How many times the box popped.
  final int boxPops;

  /// What the box does.
  final VoidCallback onToggle;

  /// What the button does; null when there is no next column.
  final VoidCallback? onMoveOn;

  /// The focus came to the box or to the button.
  final VoidCallback onReach;

  /// The box or the button was pressed. It is told before the card hears it.
  final PointerDownEventListener onPressButton;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final gap = SizedBox(width: metrics.snap(_gap));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CardButton(
          onArrive: onReach,
          onPress: onPressButton,
          child: TaskBox(
            key: const ValueKey('box'),
            task: task,
            now: now,
            pops: boxPops,
            onPressed: onToggle,
          ),
        ),
        gap,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TaskText(task: task, now: now),
              SizedBox(height: metrics.snap(_factsTop)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ExcludeSemantics(
                      child: TaskFacts(
                        task: task,
                        category: category,
                        now: now,
                        isNarrow: isNarrow,
                      ),
                    ),
                  ),
                  if ((task.status.next, onMoveOn) case (
                    final next?,
                    final onMoveOn?,
                  )) ...[
                    gap,
                    _CardButton(
                      onArrive: onReach,
                      onPress: onPressButton,
                      child: MoveButton(
                        key: const ValueKey('move'),
                        to: next,
                        isNarrow: isNarrow,
                        onPressed: onMoveOn,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tells when the focus comes to what is inside [child], and when that is
/// pressed.
class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.onArrive,
    required this.onPress,
    required this.child,
  });

  final VoidCallback onArrive;
  final PointerDownEventListener onPress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (hasFocus) {
        if (hasFocus) {
          onArrive();
        }
      },
      child: Listener(onPointerDown: onPress, child: child),
    );
  }
}
