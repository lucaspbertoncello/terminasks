import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/item/agenda_block_foot.dart';
import 'package:terminasks/ui/agenda/item/agenda_block_places.dart';
import 'package:terminasks/ui/agenda/item/agenda_extreme_tag.dart';
import 'package:terminasks/ui/agenda/item/agenda_ink.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_frame.dart';
import 'package:terminasks/ui/agenda/item/agenda_tag_and_title.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_block.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_box.dart';
import 'package:terminasks/ui/agenda/item/agenda_title.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What a block looks like: its ground, its box, its title, and at its foot the
/// hours, the grip and the fuse.
class AgendaBlockFace extends StatelessWidget {
  /// Draws [item] with its things in [places].
  const AgendaBlockFace({
    required this.item,
    required this.places,
    required this.isHovered,
    required this.isRinged,
    super.key,
  });

  /// The block that is drawn.
  final AgendaTaskBlock item;

  /// Where each thing goes.
  final AgendaBlockPlaces places;

  /// Whether the mouse is over it.
  final bool isHovered;

  /// Whether it has the ring of the selected one or of the keyboard.
  final bool isRinged;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final ink = agendaInk(item.category, theme.colors);
    final agenda = theme.tints.agenda;
    final block = item.block;
    final isDone = block.task.status == TaskStatus.done;
    return AgendaItemFrame(
      ground: block.isMoving
          ? agenda.movingGround(ink)
          : agenda.ground(ink, isHovered: isHovered, isDone: isDone),
      isRinged: isRinged,
      isMoving: block.isMoving,
      child: Stack(
        children: [
          if (places.boxArea case final area?)
            Positioned.fromRect(
              rect: area,
              child: _Box(item: item, ink: ink),
            ),
          Positioned.fromRect(
            rect: places.textArea,
            child: _Text(item: item, places: places, ink: ink),
          ),
          Positioned.fill(
            child: AgendaBlockFoot(
              block: block,
              now: item.now,
              ink: ink,
              isHovered: isHovered,
            ),
          ),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.item, required this.ink});

  final AgendaTaskBlock item;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final task = item.block.task;
    final kind = dueKind(task, now: item.now);
    return AgendaTaskBox(
      title: task.title,
      ink: ink,
      isDone: task.status == TaskStatus.done,
      isOverdue: kind == DueKind.late || kind == DueKind.over,
      isPopping: item.isPopping,
      onPressed: item.onToggle,
    );
  }
}

class _Text extends StatelessWidget {
  const _Text({required this.item, required this.places, required this.ink});

  final AgendaTaskBlock item;
  final AgendaBlockPlaces places;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final task = item.block.task;
    final isDone = task.status == TaskStatus.done;
    final (:isShort, :lines) = places.text;
    return AgendaTagAndTitle(
      tag: task.priority == TaskPriority.extreme
          ? AgendaExtremeTag(
              key: const ValueKey('extreme'),
              isDone: isDone,
              isMarkOnly: places.isMarkOnly,
            )
          : null,
      title: AgendaTitle(
        task.title,
        key: const ValueKey('title'),
        ink: ink,
        isDone: isDone,
        lines: isShort ? null : lines,
      ),
    );
  }
}
