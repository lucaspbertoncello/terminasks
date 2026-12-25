import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/agenda_arrival.dart';
import 'package:terminasks/ui/agenda/agenda_shown.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot.dart';
import 'package:terminasks/ui/agenda/item/agenda_spot_of.dart';
import 'package:terminasks/ui/board/layer/layer_focus.dart';

/// Keeps the focus on the task that has it as the weeks arrive.
class AgendaFocus {
  /// Starts with nothing to give back. The focus of the task with an id is
  /// what [nodeOf] says.
  AgendaFocus({required this.nodeOf});

  /// Finds the focus of the task with an id.
  final FocusNode Function(String id) nodeOf;

  // Who had the focus when it left the week on screen. A task that is open
  // again leaves one reading and enters another, and they do not come together.
  String? _left;

  /// Puts the focus where it belongs when [after] takes the place of [before],
  /// which is still on screen. With no task to have it, it is of [frame], the
  /// scope of the whole app.
  void follow(
    AgendaShown before,
    AgendaShown after, {
    required FocusScopeNode frame,
  }) {
    final isSameWeek = before.openDay.weekStart == after.openDay.weekStart;
    final left = isSameWeek ? _left : null;
    _left = null;
    final spot = agendaSpotOf(FocusManager.instance.primaryFocus);
    if (spot != null) {
      final id = spot.task.id;
      switch (focusOn(id, before: before.week, after: after.week)) {
        case FocusMove.none:
          // The day that is no longer the open one gets narrower, and its
          // blocks may lose their boxes.
          if (spot is HoursSpot && before.openDay != after.openDay) {
            giveFocus(nodeOf(id));
          }
        case FocusMove.toTask:
          giveFocus(nodeOf(id));
        case FocusMove.letGo:
          releaseFocus(frame);
          _left = isSameWeek ? id : null;
      }
    } else if (left != null && _isWith(frame)) {
      _left = left;
      if (after.week.has(left)) {
        // Its item is not there before the week is drawn.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _giveBack(left, frame),
        );
      }
    }
  }

  /// Forgets who had the focus.
  void clear() => _left = null;

  void _giveBack(String id, FocusScopeNode frame) {
    if (_left != id) {
      return;
    }
    _left = null;
    if (_isWith(frame)) {
      giveFocus(nodeOf(id));
    }
  }
}

bool _isWith(FocusScopeNode frame) {
  return FocusManager.instance.primaryFocus == frame;
}
