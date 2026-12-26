import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/drag/edge_scroll.dart';
import 'package:terminasks/ui/shared/drag/scroll_pace.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Where the mouse is among what scrolls: at [pointer], over the agenda, which
/// is seen in [area], with its header.
typedef AgendaDragRoom = ({Offset pointer, Rect area, TerminalMetrics metrics});

/// Scrolls the agenda while a block is dragged near its top or its foot, also
/// with the mouse still.
class AgendaDragScroll {
  /// Creates it for what [controller] scrolls, following the frames of [vsync].
  /// It asks for the room at each frame.
  AgendaDragScroll(
    this.controller, {
    required TickerProvider vsync,
    required this.findRoom,
  }) {
    _pace = ScrollPace(vsync: vsync, scroll: _scroll);
  }

  // How near the top, where the header is, and how near the foot, in pixels.
  static const double _nearTop = 90;
  static const double _nearFoot = 36;
  static const double _pixelsPerSecond = 540;

  /// Who scrolls the agenda.
  final ScrollController controller;

  /// Finds where the mouse is now.
  final AgendaDragRoom? Function() findRoom;

  late final ScrollPace _pace;
  final EdgeScroll _edges = EdgeScroll(
    nearStart: _nearTop,
    nearEnd: _nearFoot,
    pixelsPerSecond: _pixelsPerSecond,
  );

  /// The mouse moved.
  void follow() => _pace.follow();

  /// The block is not in the hand anymore.
  void stop() {
    _pace.stop();
    _edges.forget();
  }

  /// Lets the frames go.
  void dispose() => _pace.dispose();

  bool _scroll(Duration time) {
    final room = findRoom();
    return room != null &&
        _edges.pass(
          time,
          position: controller.position,
          metrics: room.metrics,
          place: room.pointer.dy,
          start: room.area.top,
          end: room.area.bottom,
        );
  }
}
