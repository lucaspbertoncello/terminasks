import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_scrolls.dart';
import 'package:terminasks/ui/board/drag/edge_scroll.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Where the mouse is among what scrolls: at [pointer], over the board, which
/// is seen in [board], and near [column], whose cards are seen in [list]. These
/// are null when no column is near.
typedef DragRoom = ({
  Offset pointer,
  Rect board,
  TaskStatus? column,
  Rect? list,
  TerminalMetrics metrics,
});

/// Scrolls the board and the column under the mouse while a card is dragged
/// near their edges, also with the mouse still.
class DragScroll {
  /// Creates it for [_scrolls], following the frames of [vsync]. It asks for
  /// the room at each frame: what scrolls changes what is under the mouse.
  DragScroll(
    this._scrolls, {
    required TickerProvider vsync,
    required this.findRoom,
  }) {
    _ticker = vsync.createTicker(_pass);
  }

  final BoardScrolls _scrolls;

  /// Finds where the mouse is now.
  final DragRoom? Function() findRoom;

  late final Ticker _ticker;
  final EdgeScroll _sideways = EdgeScroll();
  final EdgeScroll _upright = EdgeScroll();

  Duration _last = Duration.zero;

  /// The mouse moved.
  void follow() {
    if (!_ticker.isActive && _scroll(Duration.zero)) {
      _last = Duration.zero;
      unawaited(_ticker.start());
    }
  }

  /// The card is not in the hand anymore.
  void stop() {
    _ticker.stop();
    _sideways.forget();
    _upright.forget();
  }

  /// Lets the frames go.
  void dispose() => _ticker.dispose();

  void _pass(Duration elapsed) {
    final time = elapsed - _last;
    _last = elapsed;
    if (!_scroll(time)) {
      _ticker.stop();
    }
  }

  /// Gives whether something goes on.
  bool _scroll(Duration time) {
    final room = findRoom();
    if (room == null) {
      return false;
    }
    final (:pointer, :board, :column, :list, :metrics) = room;
    final goesSideways = _scrollOne(
      _scrolls.board,
      (position) => _sideways.pass(
        time,
        position: position,
        metrics: metrics,
        place: pointer.dx,
        start: board.left,
        end: board.right,
      ),
    );
    final goesUpright =
        column != null &&
        list != null &&
        _scrollOne(
          _scrolls.listOf(column),
          (position) => _upright.pass(
            time,
            position: position,
            metrics: metrics,
            place: pointer.dy,
            start: list.top,
            end: list.bottom,
          ),
        );
    return goesSideways || goesUpright;
  }

  bool _scrollOne(
    ScrollController controller,
    bool Function(ScrollPosition position) scroll,
  ) {
    final position = controller.positions.lastOrNull;
    return position != null &&
        position.hasContentDimensions &&
        position.maxScrollExtent > position.minScrollExtent &&
        scroll(position);
  }
}
