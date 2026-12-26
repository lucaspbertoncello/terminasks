import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';
import 'package:terminasks/ui/board/card/box_pops_provider.dart';
import 'package:terminasks/ui/board/card/task_card.dart';
import 'package:terminasks/ui/board/categories/category_provider.dart';
import 'package:terminasks/ui/board/drag/card_drag_area.dart';
import 'package:terminasks/ui/board/focus/card_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/clock/now_provider.dart';
import 'package:terminasks/ui/clock/second_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/play_sound_provider.dart';

/// The card of a task, with the clock, its category and what it does.
///
/// Only a card with a count to its deadline is drawn at each second.
class TaskCardView extends ConsumerWidget {
  /// Creates the card of [task].
  const TaskCardView(this.task, {required this.isNarrow, super.key})
    : isLifted = false,
      _isCopy = false;

  /// Creates a copy of the card of [task], to be only seen: the focus of the
  /// task stays with its card.
  const TaskCardView.copy(
    this.task, {
    required this.isNarrow,
    required this.isLifted,
    super.key,
  }) : _isCopy = true;

  /// What is on the card.
  final Task task;

  /// Whether the column is narrow.
  final bool isNarrow;

  /// Whether the card is lifted from the board.
  final bool isLifted;

  final bool _isCopy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final minute = ref.watch(nowProvider);
    final hasCount = Fuse.of(task, now: minute)?.text != null;
    // A skipped one is only completed, by its box.
    final isSkipped = dueKind(task, now: minute) == DueKind.skipped;
    final next = isSkipped ? null : task.status.next;
    return TaskCard(
      task: task,
      category: ref.watch(categoryProvider(task.categoryId)),
      now: hasCount ? ref.watch(secondProvider) : minute,
      isNarrow: isNarrow,
      isLifted: isLifted,
      boxPops: ref.watch(boxPopsProvider.select((pops) => pops[task.id] ?? 0)),
      onToggle: () => unawaited(ref.read(taskActionsProvider).toggle(task.id)),
      onMoveOn: next == null
          ? null
          : () => unawaited(ref.read(taskActionsProvider).move(task.id, next)),
      onSelect: () => ref.read(selectedTaskProvider.notifier).select(task.id),
      onTap: () => ref.read(playSoundProvider)(AppSound.tick),
      onEdit: () => ref
          .read(openLayerProvider.notifier)
          .open(TaskFormLayer(TaskTarget(task.id))),
      onOpenNote: () {
        if (task.noteId case final id?) {
          ref.read(notesPanelProvider.notifier).openNote(id);
        }
      },
      onGrab: _isCopy
          ? null
          : (press) =>
                CardDragArea.maybeOf(context)
                    ?.press(press, task: task, isNarrow: isNarrow),
      focusNode: _isCopy ? null : ref.watch(cardFocusProvider(task.id)),
    );
  }
}
