import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_area.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/agenda/item/agenda_item.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot.dart';
import 'package:terminasks/ui/board/categories/category_provider.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/clock/now_provider.dart';
import 'package:terminasks/ui/clock/second_provider.dart';

/// A task of the agenda, with the clock, its category, the selection and the
/// focus.
///
/// Only a block with a lit fuse is drawn at each second. The one that is
/// dragged leaves its place empty: it is drawn over all the days.
class AgendaItemView extends ConsumerWidget {
  /// Creates what goes in [spot].
  const AgendaItemView(
    this.spot, {
    required this.hasFocusOfTask,
    required this.isPopping,
    required this.onToggle,
    required this.onOpen,
    super.key,
  });

  /// The task and where it is.
  final AgendaSpot spot;

  /// Whether who takes the person to the task brings them here: a late one may
  /// be twice in the week.
  final bool hasFocusOfTask;

  /// The box pops when this turns true, also when it is born with it.
  final bool isPopping;

  /// Completes the task, or reopens it.
  final VoidCallback onToggle;

  /// Opens the task.
  final VoidCallback onOpen;

  /// The item that has [inside], or null when it is in none.
  static BuildContext? around(BuildContext inside) {
    BuildContext? found;
    inside.visitAncestorElements((ancestor) {
      if (ancestor.widget is AgendaItemView) {
        found = ancestor;
      }
      return found == null;
    });
    return found;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spot = this.spot;
    final task = spot.task;
    if (spot is HoursSpot && !spot.block.isMoving && _isDragged(ref)) {
      return const SizedBox.shrink();
    }
    final minute = ref.watch(nowProvider);
    final isLit =
        spot is HoursSpot && (Fuse.of(task, now: minute)?.isLit ?? false);
    final focusNode = hasFocusOfTask
        ? ref.watch(cardFocusProvider(task.id))
        : null;
    return AgendaItem(
      // The block that is taken, and dropped, is the same one in another place:
      // its ground and its shadow change little by little.
      key: spot is HoursSpot && focusNode != null
          ? GlobalObjectKey(focusNode)
          : null,
      spot: spot,
      category: ref.watch(categoryProvider(task.categoryId)),
      now: isLit ? ref.watch(secondProvider) : minute,
      isSelected: ref.watch(
        selectedTaskProvider.select((selected) => selected == task.id),
      ),
      onToggle: onToggle,
      onOpen: onOpen,
      focusNode: focusNode,
      isPopping: isPopping,
      onGrab: (event, {required isStretching}) {
        if (spot is HoursSpot) {
          AgendaDragArea.maybeOf(context)
              ?.press(event, block: spot.block, isStretching: isStretching);
        }
      },
    );
  }

  bool _isDragged(WidgetRef ref) {
    return ref.watch(
      agendaDragProvider.select((drag) => drag?.task.id == spot.task.id),
    );
  }
}
