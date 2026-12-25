import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/item/agenda_chip_line.dart';
import 'package:terminasks/ui/agenda/item/agenda_ink.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_frame.dart';
import 'package:terminasks/ui/shared/focus/keyboard_focus_builder.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// A task in a strip of the agenda, in one line: its box and its title, which
/// opens it. It takes the frame it is given.
class AgendaTaskChip extends StatefulWidget {
  /// Creates the chip of [task].
  const AgendaTaskChip({
    required this.task,
    required this.category,
    required this.now,
    required this.isLate,
    required this.isSelected,
    required this.onToggle,
    required this.onOpen,
    this.focusNode,
    this.isPopping = false,
    super.key,
  });

  /// The task that it shows.
  final Task task;

  /// The category of the task, or null when it has none.
  final Category? category;

  /// The moment that tells how the task stands before its deadline.
  final DateTime now;

  /// Whether it is in the strip of the late ones, which turns it red.
  final bool isLate;

  /// Whether the task is the selected one.
  final bool isSelected;

  /// Completes the task, or reopens it.
  final VoidCallback onToggle;

  /// Opens the task.
  final VoidCallback onOpen;

  /// The focus of the title, when somebody else needs to give it.
  final FocusNode? focusNode;

  /// The box pops when this turns true, also when the chip is born with it.
  final bool isPopping;

  @override
  State<AgendaTaskChip> createState() => _AgendaTaskChipState();
}

class _AgendaTaskChipState extends State<AgendaTaskChip> {
  // Holds the box and the title, to know whether the keyboard is in the chip.
  final FocusNode _group = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _isHovered = false;

  @override
  void dispose() {
    _group.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return KeyedSubtree(
      key: ValueKey('chip:${task.id}'),
      child: FocusTraversalGroup(
        child: Focus(
          focusNode: _group,
          includeSemantics: false,
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: KeyboardFocusBuilder(
              focusNode: _group,
              isWithin: true,
              builder: (_, {required isShown}) => _ChipFace(
                chip: widget,
                isHovered: _isHovered,
                isRinged: widget.isSelected || isShown,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ground of a chip and its line.
class _ChipFace extends StatelessWidget {
  const _ChipFace({
    required this.chip,
    required this.isHovered,
    required this.isRinged,
  });

  final AgendaTaskChip chip;
  final bool isHovered;
  final bool isRinged;

  @override
  Widget build(BuildContext context) {
    final AgendaTaskChip(:task, :category, :now, :isLate) = chip;
    final theme = TerminalTheme.of(context);
    final ink = isLate ? theme.colors.red : agendaInk(category, theme.colors);
    final isDone = task.status == TaskStatus.done;
    final kind = dueKind(task, now: now);
    return AgendaItemFrame(
      ground: theme.tints.agenda.ground(
        ink,
        isHovered: isHovered,
        isDone: isDone,
      ),
      isRinged: isRinged,
      child: AgendaChipLine(
        title: task.title,
        semanticLabel: taskLabel(task, now: now, category: category),
        ink: ink,
        isDone: isDone,
        isExtreme: task.priority == TaskPriority.extreme,
        isOverdue: isLate || kind == DueKind.late || kind == DueKind.over,
        isPopping: chip.isPopping,
        focusNode: chip.focusNode,
        onToggle: chip.onToggle,
        onOpen: chip.onOpen,
      ),
    );
  }
}
