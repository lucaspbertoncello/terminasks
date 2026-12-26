import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/drop_target.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/columns/still_card.dart';
import 'package:terminasks/ui/board/cursor/board_cursor.dart';
import 'package:terminasks/ui/board/drag/card_drag_area.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/drag/card_placeholder.dart';
import 'package:terminasks/ui/board/motion/board_motion.dart';
import 'package:terminasks/ui/board/motion/board_scene.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';

/// The columns of the open day. They are empty while it loads, and say why when
/// the reading fails. The cards move from one state to the next, or by the hand
/// of the person, and the cursor of the keyboard goes over them.
class BoardColumnsView extends ConsumerWidget {
  /// Creates the columns, which fill their room.
  const BoardColumnsView({this.entersInMotion = false, super.key});

  /// Whether the cards come in from the right, and are not there at once.
  final bool entersInMotion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refusesCard = ref.watch(
      cardDragProvider.select(
        (drag) => drag != null && !takesTask(TaskStatus.late, drag.task),
      ),
    );
    // The cursor hears from it that a column or the board scrolled.
    return ScrollNotificationObserver(
      child: BoardMotion(
        entersInMotion: entersInMotion,
        builder: (_, scene) => CardDragArea(
          columns: scene.columns,
          builder: (scrolls) => BoardColumns(
            columns: scene.columns,
            emptyText: scene.emptyText,
            dressNote: scene.dressNote,
            dimmed: refusesCard ? TaskStatus.late : null,
            scrolls: scrolls,
            cardBuilder: (task, {required isNarrow}) => MotionPlace(
              key: ValueKey(task.id),
              name: placeOfCard(task.id),
              child: CardPlaceholder(
                isOn: scene.placeholder == task.id,
                child: scene.dressCard(
                  task.id,
                  StillCard(task, isNarrow: isNarrow),
                ),
              ),
            ),
            above: _SelectedCursor(scene),
          ),
        ),
      ),
    );
  }
}

/// The cursor around the selected card of [scene], unless one is dragged.
/// Selecting another task draws no card again.
class _SelectedCursor extends ConsumerWidget {
  const _SelectedCursor(this.scene);

  final BoardScene scene;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedTaskProvider);
    final isHidden =
        scene.placeholder != null ||
        (selected != null && scene.isAway(selected));
    return BoardCursor(
      columns: scene.columns,
      selected: isHidden ? null : selected,
    );
  }
}
