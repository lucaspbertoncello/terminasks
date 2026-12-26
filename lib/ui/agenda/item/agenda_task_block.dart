import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/item/agenda_block_face.dart';
import 'package:terminasks/ui/agenda/item/agenda_block_places.dart';
import 'package:terminasks/ui/agenda/item/agenda_hour_item.dart';
import 'package:terminasks/ui/agenda/item/span_hours.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What a press on a block asks for: that it be moved, or stretched by its
/// grip.
typedef AgendaGrab = void Function(
  PointerDownEvent event, {
  required bool isStretching,
});

/// A task in the hours of the agenda. It takes the frame it is given.
class AgendaTaskBlock extends StatelessWidget {
  /// Creates the block of [block].
  const AgendaTaskBlock({
    required this.block,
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

  /// The task and where it is in its day.
  final AgendaBlock block;

  /// The category of the task, or null when it has none.
  final Category? category;

  /// The moment that tells how the task stands before its deadline.
  final DateTime now;

  /// Whether the task is the selected one.
  final bool isSelected;

  /// Completes the task, or reopens it.
  final VoidCallback onToggle;

  /// Opens the task.
  final VoidCallback onOpen;

  /// The focus of the block, when somebody else needs to give it.
  final FocusNode? focusNode;

  /// The box pops when this turns true, also when the block is born with it.
  final bool isPopping;

  /// Hears the main button going down where the block can be taken, of a mouse,
  /// a pen or a finger, which the event tells apart. A done task cannot be
  /// taken.
  final AgendaGrab? onGrab;

  @override
  Widget build(BuildContext context) {
    final task = block.task;
    final metrics = TerminalTheme.of(context).metrics;
    return KeyedSubtree(
      key: ValueKey('block:${task.id}'),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final places = AgendaBlockPlaces(constraints.biggest, metrics);
          return AgendaHourItem(
            semanticLabel: taskLabel(task, now: now, category: category),
            tooltip: '${task.title} · ${spanHours(block.span)}',
            cursor: block.isMoving
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            focusNode: focusNode,
            onOpen: onOpen,
            onPress: (event) => _press(event, places),
            builder: (_, {required isHovered, required isFocused}) {
              return AgendaBlockFace(
                block: block,
                category: category,
                now: now,
                isPopping: isPopping,
                onToggle: onToggle,
                places: places,
                isHovered: isHovered,
                isRinged: isSelected || isFocused,
              );
            },
          );
        },
      ),
    );
  }

  /// Whether the press is on the box, which keeps the focus away from the block;
  /// any other one of the main button takes the block. The grip is over the box.
  bool _press(PointerDownEvent event, AgendaBlockPlaces places) {
    final isDone = block.task.status == TaskStatus.done;
    final isOnGrip = !isDone && places.isOnGrip(event.localPosition);
    final box = places.boxArea;
    if (!isOnGrip && box != null && box.contains(event.localPosition)) {
      return true;
    }
    if (!isDone && event.buttons == kPrimaryButton) {
      onGrab?.call(event, isStretching: isOnGrip);
    }
    return false;
  }
}
