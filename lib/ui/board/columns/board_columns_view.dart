import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/cursor/board_cursor.dart';
import 'package:terminasks/ui/board/motion/board_motion.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';

/// The columns of the open day. They are empty while it loads, and say why when
/// the reading fails. The cards move from one state to the next, and the cursor
/// of the keyboard goes over them.
class BoardColumnsView extends StatelessWidget {
  /// Creates the columns, which fill their room.
  const BoardColumnsView({this.entersInMotion = false, super.key});

  /// Whether the cards come in from the right, and are not there at once.
  final bool entersInMotion;

  @override
  Widget build(BuildContext context) {
    // The cursor hears from it that a column or the board scrolled.
    return ScrollNotificationObserver(
      child: BoardMotion(
        entersInMotion: entersInMotion,
        builder: (_, scene) => BoardColumns(
          columns: scene.columns,
          emptyText: scene.emptyText,
          dressNote: scene.dressNote,
          cardBuilder: (task, {required isNarrow}) => MotionPlace(
            key: ValueKey(task.id),
            name: placeOfCard(task.id),
            child: scene.dressCard(
              task.id,
              // While a card moves, it is not painted again.
              RepaintBoundary(child: TaskCardView(task, isNarrow: isNarrow)),
            ),
          ),
          // Selecting another task draws no card again.
          above: Consumer(
            builder: (_, ref, _) {
              final selected = ref.watch(selectedTaskProvider);
              final isAway = selected != null && scene.isAway(selected);
              return BoardCursor(
                columns: scene.columns,
                selected: isAway ? null : selected,
              );
            },
          ),
        ),
      ),
    );
  }
}
