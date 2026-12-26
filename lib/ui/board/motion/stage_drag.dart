import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/dragged_columns.dart';
import 'package:terminasks/domain/board/drop_target.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/box_pops_provider.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/drag/card_drag.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/board_scene.dart';
import 'package:terminasks/ui/board/motion/card_landing.dart';
import 'package:terminasks/ui/board/motion/slide_cards.dart';
import 'package:terminasks/ui/board/motion/trip_sounds.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_motion.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What a drag changes on the stage of the board: the card is only a frame,
/// which goes from place to place, and the others make room for it.
class StageDrag {
  /// Creates it, with nothing dragged, for the stage of [_ref], where what is
  /// dropped is heard as [_sounds].
  StageDrag(this._ref, this._sounds);

  final WidgetRef _ref;
  final TripSounds _sounds;

  CardDrag? _drag;
  List<BoardColumn> _shown = const [];

  /// [scene] as the drag leaves it, inside [filter].
  BoardScene dress(BoardScene scene, BoardFilter filter) {
    final drag = _drag;
    _shown = drag == null
        ? scene.columns
        : draggedColumns(
            scene.columns,
            drag.task,
            over: drag.over,
            place: drag.place,
            showsEmptyLate:
                takesTask(TaskStatus.late, drag.task) &&
                filter.showsColumn(TaskStatus.late),
          );
    return (
      columns: _shown,
      emptyText: scene.emptyText,
      isAway: scene.isAway,
      dressCard: scene.dressCard,
      dressNote: scene.dressNote,
      placeholder: drag?.task.id,
    );
  }

  /// The drag is now [next], or over with null: the others go from where they
  /// are seen to their next places, at once when the drag was [isRefused].
  void follow(CardDrag? next, {required bool isRefused}) {
    final last = _drag;
    if (next == null) {
      final duration = isRefused ? Duration.zero : _motion.makeRoom;
      slideCards(_ref.context, _shown, duration);
    } else if (last == null ||
        next.over != last.over ||
        next.place != last.place) {
      slideCards(_ref.context, _shown, _motion.dragRoom);
      // In another column it is another card.
      _places?.carry(placeOfCard(next.task.id), _motion.dragRoom);
    }
    if (next != null && next.isFalling) {
      _standStill(placeOfCard(next.task.id));
    }
    _drag = next;
  }

  /// The card of the task [id], which was leaving, is not seen anymore. The
  /// dragged one stays between the ones that it was between.
  void closeRoom(String id) {
    final dragged = _drag?.task.id;
    if (dragged == null) {
      return;
    }
    for (final (:status, :tasks) in _shown) {
      final others = tasks.map((task) => task.id).where((id) => id != dragged);
      final place = others.toList().indexOf(id);
      if (place >= 0) {
        _ref.read(cardDragProvider.notifier).closeRoom(status, place);
      }
    }
    // Another one may go before the board is built again.
    _shown = [
      for (final (:status, :tasks) in _shown)
        (status: status, tasks: tasks.where((task) => task.id != id).toList()),
    ];
  }

  /// Gives [picture] with the card of [last] where it was dropped, now as it
  /// was [saved], which is heard. The box of one that is now done pops.
  BoardPicture leave(BoardPicture picture, CardDrag last, Task saved) {
    _sounds.drop(last, saved);
    final isDone = saved.status == TaskStatus.done;
    if (isDone &&
        last.task.status != TaskStatus.done &&
        saved.day == picture.day) {
      _ref.read(boxPopsProvider.notifier).pop(saved.id);
    }
    return (
      day: picture.day,
      filter: picture.filter,
      columns: draggedColumns(
        picture.columns ?? const [],
        saved,
        over: last.over,
        place: last.place,
      ),
    );
  }

  /// The card of the task [id] is back in its place in [picture], if it is
  /// still there: the person goes on from it.
  void returnCard(String id, BoardPicture picture) {
    final task = taskIn(picture.columns ?? const [], id);
    if (task != null) {
      CardLanding(_ref).arrive(task);
    }
  }

  MotionPlacesState? get _places => MotionPlaces.maybeOf(_ref.context);

  TerminalMotion get _motion => TerminalTheme.of(_ref.context).motion;

  /// The copy falls to where the frame is, which does not go on sliding.
  void _standStill(String name) {
    final places = _places;
    places?.slide({name: ?places.shownOf(name)}, Duration.zero);
  }
}
