import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/card_frame.dart';
import 'package:terminasks/ui/board/card/double_click.dart';
import 'package:terminasks/ui/board/card/task_card_body.dart';

/// A task on the board. It takes the width it is given.
///
/// The keyboard reaches it, then its box and its button. It draws no focus ring
/// of its own: the cursor of the board shows which one is selected.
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

  /// The card was pressed outside of its buttons, and may be dragged.
  final void Function(PointerDownEvent press)? onGrab;

  /// The focus of the card, when somebody else needs to give it.
  final FocusNode? focusNode;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  final DoubleClick _clicks = DoubleClick();
  final FocusNode _ownFocus = FocusNode();
  bool _isHovered = false;

  // The last press on the box or on the button, which come before the card.
  int? _buttonPointer;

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
    _clicks.dispose();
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
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: Listener(
                onPointerDown: _press,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapUp: _tap,
                  onTapCancel: _clicks.cancel,
                  child: CardFrame(
                    isHovered: _isHovered,
                    isSkipped: dueKind(task, now: now) == DueKind.skipped,
                    isLifted: widget.isLifted,
                    fuse: Fuse.of(task, now: now),
                    child: TaskCardBody(
                      task: task,
                      category: category,
                      now: now,
                      isNarrow: isNarrow,
                      boxPops: widget.boxPops,
                      onToggle: () => _act(widget.onToggle),
                      onMoveOn: onMoveOn == null ? null : () => _act(onMoveOn),
                      onReach: widget.onSelect,
                      onPressButton: (press) => _buttonPointer = press.pointer,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Hears every press, also the ones on the buttons.
  void _press(PointerDownEvent event) {
    if (event.buttons == kPrimaryButton) {
      _clicks.press(event.position);
    }
    // A finger may be about to scroll: it selects when it taps.
    if (event.kind == PointerDeviceKind.mouse) {
      _select();
    }
    if (event.pointer != _buttonPointer) {
      widget.onGrab?.call(event);
    }
  }

  void _tap(TapUpDetails details) {
    if (details.kind != PointerDeviceKind.mouse) {
      _select();
    }
    widget.onTap();
    if (_clicks.release()) {
      widget.onEdit();
    }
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
