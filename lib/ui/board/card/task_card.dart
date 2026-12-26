import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/card/card_frame.dart';
import 'package:terminasks/ui/board/card/card_pointer.dart';
import 'package:terminasks/ui/board/card/task_card_body.dart';

/// A task on the board. It takes the width it is given.
///
/// The keyboard reaches it, then its box, its link and its button. It draws no
/// focus ring of its own: the cursor of the board shows which one is selected.
class TaskCard extends StatefulWidget {
  /// Creates the card of [task].
  const TaskCard({
    required this.task,
    required this.category,
    required this.now,
    required this.isNarrow,
    required this.onToggle,
    required this.onMoveOn,
    required this.onSelect,
    required this.onTap,
    required this.onEdit,
    required this.onOpenNote,
    this.onGrab,
    this.isLifted = false,
    this.boxPops = 0,
    this.focusNode,
    super.key,
  });

  /// What is on the card.
  final Task task;

  /// Its category, or null when it has none.
  final Category? category;

  /// The moment that tells how the task stands before its deadline.
  final DateTime now;

  /// Whether the column is narrow, which leaves only the arrow on the button.
  final bool isNarrow;

  /// Whether the card is lifted from the board.
  final bool isLifted;

  /// How many times its box popped: one more makes it pop.
  final int boxPops;

  /// Completes the task, or reopens it.
  final VoidCallback onToggle;

  /// Takes the task to the next column; null when it goes to none.
  final VoidCallback? onMoveOn;

  /// The mouse pressed on the card, a finger tapped it, or the focus came to it
  /// or to one of its buttons. It may tell of a card that is already selected.
  final VoidCallback onSelect;

  /// A whole click on the card, or a tap of a finger, outside of its buttons.
  /// Not a press that goes away from it.
  final VoidCallback onTap;

  /// Two clicks on the card, outside of its buttons.
  final VoidCallback onEdit;

  /// Opens the note of the task, from the link that a card with one has. It
  /// neither selects the card nor gives it the focus.
  final VoidCallback onOpenNote;

  /// The card was pressed outside of its buttons, and may be dragged.
  final void Function(PointerDownEvent press)? onGrab;

  /// The focus of the card, when somebody else needs to give it.
  final FocusNode? focusNode;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  final FocusNode _ownFocus = FocusNode();

  FocusNode get _focus => widget.focusNode ?? _ownFocus;

  @override
  void deactivate() {
    // Otherwise Flutter gives the focus to the last card that had it, and that
    // one would be selected.
    _focus.unfocus();
    super.deactivate();
  }

  @override
  void dispose() {
    _ownFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TaskCard(:task, :category, :now, :isNarrow, :onMoveOn) = widget;
    // Its own group: the keyboard goes through all of a card before the next.
    return FocusTraversalGroup(
      key: ValueKey('card:${task.id}'),
      child: TapRegion(
        // As in a browser: a click anywhere else takes the focus away.
        onTapOutside: (_) => _focus.unfocus(),
        child: Semantics(
          container: true,
          label: taskLabel(task, now: now, category: category),
          child: Focus(
            focusNode: _focus,
            onFocusChange: (_) {
              if (_focus.hasPrimaryFocus) {
                widget.onSelect();
              }
            },
            child: CardPointer(
              onSelect: _select,
              onTap: widget.onTap,
              onEdit: widget.onEdit,
              onGrab: widget.onGrab,
              builder:
                  ({
                    required isHovered,
                    required onPressButton,
                    required onPressLink,
                  }) => CardFrame(
                    isHovered: isHovered,
                    isSkipped: dueKind(task, now: now) == DueKind.skipped,
                    isLifted: widget.isLifted,
                    // As in today's app, whatever its state.
                    cutsOverflow: task.priority == TaskPriority.extreme,
                    fuse: Fuse.of(task, now: now),
                    child: TaskCardBody(
                      task: task,
                      category: category,
                      now: now,
                      isNarrow: isNarrow,
                      boxPops: widget.boxPops,
                      onToggle: () => _act(widget.onToggle),
                      onMoveOn: onMoveOn == null ? null : () => _act(onMoveOn),
                      onOpenNote: widget.onOpenNote,
                      onReach: widget.onSelect,
                      onPressButton: onPressButton,
                      onPressLink: onPressLink,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  /// What a button does. One that a finger or the screen reader pressed selects
  /// the card first, as the mouse and the keyboard already did.
  void _act(VoidCallback action) {
    if (!_focus.hasFocus) {
      _select();
    }
    action();
  }

  void _select() {
    widget.onSelect();
    // What had the focus lets it go in this same event, and would take the
    // request along.
    scheduleMicrotask(_focus.requestFocus);
  }
}
