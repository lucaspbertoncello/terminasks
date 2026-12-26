import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/item/agenda_block_foot.dart';
import 'package:terminasks/ui/agenda/item/agenda_block_places.dart';
import 'package:terminasks/ui/agenda/item/agenda_extreme_tag.dart';
import 'package:terminasks/ui/agenda/item/agenda_ink.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_frame.dart';
import 'package:terminasks/ui/agenda/item/agenda_tag_and_title.dart';
import 'package:terminasks/ui/agenda/item/agenda_task_box.dart';
import 'package:terminasks/ui/agenda/item/agenda_title.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What a block looks like: its ground, its box, its title, and at its foot the
/// hours, the grip and the fuse.
class AgendaBlockFace extends StatelessWidget {
  /// Draws [block] with its things in [places].
  const AgendaBlockFace({
    required this.block,
    required this.category,
    required this.now,
    required this.isPopping,
    required this.onToggle,
    required this.places,
    required this.isHovered,
    required this.isRinged,
    super.key,
  });

  /// The task and where it is in its day.
  final AgendaBlock block;

  /// The category of the task, or null when it has none.
  final Category? category;

  /// The moment that tells how the task stands before its deadline.
  final DateTime now;

  /// The box pops when this turns true, also when the block is born with it.
  final bool isPopping;

  /// Completes the task, or reopens it.
  final VoidCallback onToggle;

  /// Where each thing goes.
  final AgendaBlockPlaces places;

  /// Whether the mouse is over it.
  final bool isHovered;

  /// Whether it has the ring of the selected one or of the keyboard.
  final bool isRinged;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final ink = agendaInk(category, theme.colors);
    final agenda = theme.tints.agenda;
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
              child: _Box(face: this, ink: ink),
            ),
          Positioned.fromRect(
            rect: places.textArea,
            child: _Text(task: block.task, places: places, ink: ink),
          ),
          Positioned.fill(
            child: AgendaBlockFoot(
              block: block,
              now: now,
              ink: ink,
              isHovered: isHovered,
            ),
          ),
        ],
      ),
    );
  }
}

class _Box extends StatefulWidget {
  const _Box({required this.face, required this.ink});

  final AgendaBlockFace face;
  final Color ink;

  @override
  State<_Box> createState() => _BoxState();
}

class _BoxState extends State<_Box> {
  @override
  void deactivate() {
    // The block got too narrow for it. Otherwise Flutter gives the focus to the
    // last item that had it, and that one would be selected.
    final block = Focus.of(context, createDependency: false);
    if (block.hasFocus && !block.hasPrimaryFocus) {
      giveFocus(block);
    }
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final _Box(:face, :ink) = widget;
    final task = face.block.task;
    return AgendaTaskBox(
      title: task.title,
      ink: ink,
      isDone: task.status == TaskStatus.done,
      isOverdue: dueKind(task, now: face.now).isOverdue,
      isPopping: face.isPopping,
      onPressed: face.onToggle,
    );
  }
}

class _Text extends StatelessWidget {
  const _Text({required this.task, required this.places, required this.ink});

  final Task task;
  final AgendaBlockPlaces places;
  final Color ink;

  @override
  Widget build(BuildContext context) {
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
