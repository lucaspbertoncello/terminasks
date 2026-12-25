import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/agenda/item/agenda_hour_item.dart';
import 'package:terminasks/ui/agenda/item/agenda_plate_face.dart';
import 'package:terminasks/ui/agenda/item/span_hours.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

/// What a task of a day that is over left: a small plate with a drawing of what
/// became of it. It takes the frame it is given, and opens the task.
class AgendaPlate extends StatelessWidget {
  /// Creates the plate of [task].
  const AgendaPlate({
    required this.task,
    required this.category,
    required this.now,
    required this.outcome,
    required this.span,
    required this.isSelected,
    required this.onOpen,
    this.focusNode,
    super.key,
  });

  /// The task that it stands for.
  final Task task;

  /// The category of the task, or null when it has none.
  final Category? category;

  /// The moment that tells how the task stands before its deadline.
  final DateTime now;

  /// What became of the task.
  final AgendaOutcome outcome;

  /// Its hours; null in a strip.
  final DaySpan? span;

  /// Whether the task is the selected one.
  final bool isSelected;

  /// Opens the task.
  final VoidCallback onOpen;

  /// The focus of the plate, when somebody else needs to give it.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final label = taskLabel(task, now: now, category: category);
    final said = '${task.title} · ${outcome.label}';
    final span = this.span;
    if (span == null) {
      return KeyedSubtree(
        key: ValueKey('chip:${task.id}'),
        child: _StripPlate(plate: this, label: label, said: said),
      );
    }
    return KeyedSubtree(
      key: ValueKey('block:${task.id}'),
      child: AgendaHourItem(
        semanticLabel: label,
        tooltip: '$said · ${spanHours(span)}',
        cursor: SystemMouseCursors.click,
        focusNode: focusNode,
        onOpen: onOpen,
        builder: (_, {required isHovered, required isFocused}) {
          return AgendaPlateFace(
            outcome: outcome,
            isHovered: isHovered,
            isRinged: isSelected || isFocused,
          );
        },
      ),
    );
  }
}

/// In a strip, the plate is a button like any other.
class _StripPlate extends StatelessWidget {
  const _StripPlate({
    required this.plate,
    required this.label,
    required this.said,
  });

  final AgendaPlate plate;
  final String label;
  final String said;

  @override
  Widget build(BuildContext context) {
    return TerminalTooltip(
      text: said,
      child: Pressable(
        onPressed: plate.onOpen,
        semanticLabel: label,
        focusNode: plate.focusNode,
        cornerRadius: TerminalCorners.panel,
        builder: (_, states) => AgendaPlateFace(
          outcome: plate.outcome,
          isHovered: states.contains(WidgetState.hovered),
          isRinged: plate.isSelected || states.contains(WidgetState.focused),
        ),
      ),
    );
  }
}
