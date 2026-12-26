import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// All that says where the hours are in what scrolls, and where it opens.
typedef AgendaScene = ({
  AgendaWeek week,
  AgendaSize size,
  Day today,
  DateTime now,
  TerminalMetrics metrics,
});

/// What is in the middle of what scrolls, in [minute]s of the day, with the
/// scroll at [place] and [room] for it.
typedef _Middle = ({double minute, double place, double room});

/// Where the agenda is scrolled to.
///
/// Until the person touches it, it is where the agenda opens. From then on it
/// is where the person left it: the same hour in the same place, whatever comes
/// above the hours, and the same hour in the middle, however high they are.
class AgendaScrollPlace {
  /// Starts where [_scene] opens.
  AgendaScrollPlace(this._scene);

  AgendaScene _scene;
  bool _isTouched = false;

  // Of the last change of height, for the next one: the scroll stops on whole
  // pixels, and what it loses in each change would add up.
  _Middle? _middle;

  /// Who scrolls the agenda.
  late final ScrollController controller = ScrollController(
    // The end of what scrolls is not known yet: the first layout cuts it.
    initialScrollOffset: _scene.metrics.snap(_openingOf(_scene)),
    keepScrollOffset: false,
  );

  /// Lets the controller go.
  void dispose() => controller.dispose();

  /// From now on, it stays where the person leaves it.
  void hold() => _isTouched = true;

  /// Goes to where [scene] has to be seen. It is called before the scene is
  /// laid out, for both to be in the same frame.
  void follow(AgendaScene scene) {
    final before = _scene;
    _scene = scene;
    if (!controller.hasClients) {
      return;
    }
    final position = controller.position;
    final middle = before.size.hourHeight == scene.size.hourHeight
        ? null
        : _middleOf(position, before);
    final wished = switch (middle) {
      _ when !_isTouched => _openingOf(scene),
      null => _sameHour(position.pixels, before, scene),
      final minute => _topOf(minute, scene) - position.viewportDimension / 2,
    };
    // What the person sets in motion goes through parts of a pixel. As long as
    // nothing changes above the hours, it is not stopped.
    final isOnItsWay =
        position.isScrollingNotifier.value && wished == position.pixels;
    final place = clampDouble(
      isOnItsWay ? wished : scene.metrics.snap(wished),
      0,
      _endOf(scene, room: position.viewportDimension),
    );
    if (middle != null) {
      final room = position.viewportDimension;
      _middle = (minute: middle, place: place, room: room);
    } else if (before.week != scene.week || before.metrics != scene.metrics) {
      _middle = null;
    }
    if (place != position.pixels) {
      _jump(position, place);
    }
  }

  /// The minute of the day in the middle of what scrolls, or null when it is
  /// above the hours. It is the one of the last change of height until the
  /// scroll goes anywhere else.
  double? _middleOf(ScrollPosition position, AgendaScene scene) {
    final ScrollPosition(:pixels, viewportDimension: room) = position;
    final last = _middle;
    if (last != null && last.place == pixels && last.room == room) {
      return last.minute;
    }
    final inHours = pixels + room / 2 - hoursTop(scene.week, scene.metrics);
    final hours = scene.week.firstHour + inHours / scene.size.hourHeight;
    return inHours < 0 ? null : hours * Duration.minutesPerHour;
  }

  /// Puts [position] at [place], which may be past the end that it knows: it is
  /// the one of the scene before.
  void _jump(ScrollPosition position, double place) {
    position
      // It stops what was scrolling and tells who follows it. Past the end, it
      // would come back as a spring.
      ..jumpTo(min(place, position.maxScrollExtent))
      ..correctPixels(place);
  }
}

/// How far [scene] scrolls in [room], in whole pixels.
double _endOf(AgendaScene scene, {required double room}) {
  final (:week, :size, today: _, now: _, :metrics) = scene;
  final height =
      hoursTop(week, metrics) + hoursHeight(_scaleOf(week, size), metrics);
  return metrics.wholeWithin(max(0, height - room));
}

/// How far down what scrolls [minute] of the day is.
double _topOf(double minute, AgendaScene scene) {
  return hoursTop(scene.week, scene.metrics) +
      minuteTop(minute, _scaleOf(scene.week, scene.size));
}

double _openingOf(AgendaScene scene) {
  return openingOffset(
    scene.week,
    scale: _scaleOf(scene.week, scene.size),
    now: scene.now,
    today: scene.today,
  );
}

/// Where the hours that were seen from [place], in [before], are seen in [after]
/// at the same height of the window. The start stays the start.
double _sameHour(double place, AgendaScene before, AgendaScene after) {
  if (place == 0) {
    return 0;
  }
  final earlier = before.week.firstHour - after.week.firstHour;
  final further =
      hoursTop(after.week, after.metrics) -
      hoursTop(before.week, before.metrics) +
      earlier * after.size.hourHeight;
  return place + further;
}

AgendaScale _scaleOf(AgendaWeek week, AgendaSize size) {
  return (firstHour: week.firstHour, hourHeight: size.hourHeight);
}
