import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/card_columns.dart';
import 'package:terminasks/ui/board/card/move_button.dart';
import 'package:terminasks/ui/board/card/note_link.dart';
import 'package:terminasks/ui/board/card/task_box.dart';
import 'package:terminasks/ui/board/card/task_facts.dart';
import 'package:terminasks/ui/board/card/task_text.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What is on a card: the box and, beside it, the text, the facts, the link to
/// the note and the button, as `CardColumns` puts them.
///
/// The screen reader hears only the box, the link and the button: whoever uses
/// it says the label of the card.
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
    required this.onOpenNote,
    required this.onReach,
    required this.onPressButton,
    required this.onPressLink,
    super.key,
  });

  static const double _gap = 10;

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

  /// What the link to the note does.
  final VoidCallback onOpenNote;

  /// The focus came to the box, to the link or to the button.
  final VoidCallback onReach;

  /// The box or the button was pressed. It is told before the card hears it.
  final PointerDownEventListener onPressButton;

  /// The link was pressed. It is told before the card hears it.
  final PointerDownEventListener onPressLink;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _reached(
          TaskBox(
            key: const ValueKey('box'),
            task: task,
            now: now,
            pops: boxPops,
            onPressed: onToggle,
          ),
        ),
        SizedBox(width: metrics.snap(_gap)),
        Expanded(child: _columns()),
      ],
    );
  }

  Widget _columns() {
    return CardColumns(
      text: TaskText(task: task, now: now),
      facts: ExcludeSemantics(
        child: TaskFacts(
          task: task,
          category: category,
          now: now,
          isNarrow: isNarrow,
        ),
      ),
      note: task.noteId == null
          ? null
          : _reached(
              NoteLink(
                key: const ValueKey('note'),
                isNarrow: isNarrow,
                onPressed: onOpenNote,
              ),
              onPress: onPressLink,
            ),
      button: switch ((task.status.next, onMoveOn)) {
        (final next?, final onMoveOn?) => _reached(
          MoveButton(
            key: const ValueKey('move'),
            to: next,
            isNarrow: isNarrow,
            onPressed: onMoveOn,
          ),
        ),
        _ => null,
      },
    );
  }

  Widget _reached(Widget child, {PointerDownEventListener? onPress}) {
    return _CardButton(
      onArrive: onReach,
      onPress: onPress ?? onPressButton,
      child: child,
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
