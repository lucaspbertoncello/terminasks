import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_scrolls.dart';
import 'package:terminasks/ui/shared/drag/edge_scroll.dart';
import 'package:terminasks/ui/shared/drag/scroll_pace.dart';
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
    _pace = ScrollPace(vsync: vsync, scroll: _scroll);
  }

  // How near an edge, in pixels.
  static const double _edge = 56;
  static const double _pixelsPerSecond = 600;

  final BoardScrolls _scrolls;

  /// Finds where the mouse is now.
  final DragRoom? Function() findRoom;

  late final ScrollPace _pace;
  final EdgeScroll _sideways = _newEdgeScroll();
  final EdgeScroll _upright = _newEdgeScroll();

  static EdgeScroll _newEdgeScroll() {
    return EdgeScroll(
      nearStart: _edge,
      nearEnd: _edge,
      pixelsPerSecond: _pixelsPerSecond,
    );
  }

  /// The mouse moved.
  void follow() => _pace.follow();

  /// The card is not in the hand anymore.
  void stop() {
    _pace.stop();
    _sideways.forget();
    _upright.forget();
  }

  /// Lets the frames go.
  void dispose() => _pace.dispose();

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
