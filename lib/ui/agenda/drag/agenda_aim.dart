import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/dragged_times.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/agenda_heights.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// What the agenda has on screen while a block of it may be dragged.
typedef AgendaGround = ({AgendaWeek week, Day openDay, AgendaSize size});

/// Reads the day and the minute under the mouse, as the agenda is now.
class AgendaAim {
  const AgendaAim._(this._ground, this._metrics, this._position, this._area);

  /// The aim over [ground], which [controller] scrolls. Null before it is laid
  /// out, and after it left the screen.
  static AgendaAim? of(
    AgendaGround ground, {
    required ScrollController controller,
    required TerminalMetrics metrics,
  }) {
    if (!controller.hasClients) {
      return null;
    }
    final position = controller.position;
    final area = position.context.storageContext.findRenderObject();
    return area is RenderBox && area.hasSize
        ? AgendaAim._(ground, metrics, position, area)
        : null;
  }

  final AgendaGround _ground;
  final TerminalMetrics _metrics;
  final ScrollPosition _position;
  final RenderBox _area;

  /// Where what scrolls is seen in the window, with its header.
  Rect get area => _area.localToGlobal(Offset.zero) & _area.size;

  /// Where [drag] would be left with the mouse at [pointer]. When it is moved,
  /// the block is held [grab] minutes after its start.
  ///
  /// It is never before the first hour of the agenda, one of a routine never
  /// changes its day, and beside the seven days it stays in the one that it had.
  ({Day day, TaskTimes times}) targetOf(
    AgendaDrag drag,
    Offset pointer, {
    required double grab,
  }) {
    final point = at(pointer);
    if (drag.isStretching) {
      return (
        day: drag.day,
        times: stretchedTimes(drag.from, toMinute: point.minute),
      );
    }
    final first = _ground.week.firstHour * Duration.minutesPerHour;
    return (
      day: drag.task.isRoutine ? drag.day : point.day ?? drag.day,
      times: movedTimes(
        drag.from,
        toMinute: max(first.toDouble(), point.minute - grab),
      ),
    );
  }

  /// The day and the minute under [pointer]. The day is null beside the seven.
  ({Day? day, double minute}) at(Offset pointer) {
    final (:week, :openDay, :size) = _ground;
    return agendaPointAt(
      _area.globalToLocal(pointer).translate(0, _position.pixels),
      week: week,
      scale: (firstHour: week.firstHour, hourHeight: size.hourHeight),
      edges: dayEdges(
        width: _area.size.width,
        weights: size.weightsFor(openDay),
        metrics: _metrics,
      ),
      hoursTop: hoursTop(week, _metrics),
    );
  }
}
