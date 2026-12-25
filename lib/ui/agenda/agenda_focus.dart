import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/ui/agenda/agenda_arrival.dart';
import 'package:terminasks/ui/agenda/item/agenda_item_view.dart';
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
    AgendaWeek before,
    AgendaWeek after, {
    required FocusScopeNode frame,
  }) {
    final isSameWeek = before.days.first.day == after.days.first.day;
    final left = isSameWeek ? _left : null;
    _left = null;
    final id = _focusedTask();
    if (id != null) {
      switch (focusOn(id, before: before, after: after)) {
        case FocusMove.none:
          break;
        case FocusMove.toTask:
          giveFocus(nodeOf(id));
        case FocusMove.letGo:
          releaseFocus(frame);
          _left = isSameWeek ? id : null;
      }
    } else if (left != null && _isWith(frame)) {
      _left = left;
      if (after.has(left)) {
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

/// The id of the task whose item, or whose box, has the focus.
String? _focusedTask() {
  final focused = FocusManager.instance.primaryFocus?.context;
  final item = focused == null ? null : AgendaItemView.around(focused);
  return switch (item?.widget) {
    AgendaItemView(:final spot) => spot.task.id,
    _ => null,
  };
}

bool _isWith(FocusScopeNode frame) {
  return FocusManager.instance.primaryFocus == frame;
}
