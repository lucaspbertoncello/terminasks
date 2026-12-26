import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/agenda/item/agenda_plate.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_block.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_chip.dart';

/// A task of the agenda, drawn as what it is in its place: a plate when there
/// is something to tell of it and, otherwise, a block in the hours or a chip in
/// a strip. It takes the frame it is given.
class AgendaItem extends StatelessWidget {
  /// Creates what goes in [spot].
  const AgendaItem({
    required this.spot,
    required this.category,
    required this.now,
    required this.isSelected,
    required this.onToggle,
    required this.onOpen,
    this.focusNode,
    this.isPopping = false,
    this.onGrab,
    super.key,
  });

  /// The task and where it is.
  final AgendaSpot spot;

  /// The category of the task, or null when it has none.
  final Category? category;

  /// The moment that tells how the task stands before its deadline.
  final DateTime now;

  /// Whether the task is the selected one.
  final bool isSelected;

  /// Completes the task, or reopens it. A plate does not ask for it.
  final VoidCallback onToggle;

  /// Opens the task.
  final VoidCallback onOpen;

  /// The focus of the item, when somebody else needs to give it.
  final FocusNode? focusNode;

  /// The box pops when this turns true, also when it is born with it.
  final bool isPopping;

  /// Hears the press that may drag a block. Nothing else is dragged.
  final AgendaGrab? onGrab;

  @override
  Widget build(BuildContext context) {
    final spot = this.spot;
    if (spot.outcome case final outcome?) {
      return AgendaPlate(
        task: spot.task,
        category: category,
        now: now,
        outcome: outcome,
        span: spot is HoursSpot ? spot.block.span : null,
        isSelected: isSelected,
        onOpen: onOpen,
        focusNode: focusNode,
      );
    }
    return switch (spot) {
      HoursSpot(:final block) => AgendaTaskBlock(
        block: block,
        category: category,
        now: now,
        isSelected: isSelected,
        onToggle: onToggle,
        onOpen: onOpen,
        focusNode: focusNode,
        isPopping: isPopping,
        onGrab: onGrab,
      ),
      StripSpot(:final isLate) => AgendaTaskChip(
        task: spot.task,
        category: category,
        now: now,
        isLate: isLate,
        isSelected: isSelected,
        onToggle: onToggle,
        onOpen: onOpen,
        focusNode: focusNode,
        isPopping: isPopping,
      ),
    };
  }
}
