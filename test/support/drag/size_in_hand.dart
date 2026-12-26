import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';

import '../pump/pump_agenda_day.dart';
import 'mouse_in_hand.dart';

/// Where the border on the left of [day] is grabbed in the header.
Offset borderBefore(WidgetTester tester, Day day) {
  return tester.getRect(agendaDay(day)).centerLeft;
}

/// Where the column of the hours is grabbed, in the middle of what is seen.
Offset onTheHours(WidgetTester tester) {
  final hours = tester.getCenter(find.byKey(const ValueKey('hours')));
  return Offset(hours.dx, agendaSight(tester).center.dy);
}

/// What is dragged to size the agenda: where it is grabbed, a way to drag it, the
/// cursor meanwhile and where its size is saved.
typedef AgendaGrip = ({
  String name,
  Offset Function(WidgetTester tester) placeOf,
  Offset way,
  MouseCursor cursor,
  SettingKey key,
});

/// The column of the hours, and the border before friday, 25/12/2026.
final List<AgendaGrip> agendaGrips = [
  (
    name: 'the hours',
    placeOf: onTheHours,
    way: const Offset(0, 30),
    cursor: SystemMouseCursors.resizeUpDown,
    key: SettingKey.agendaRowHeight,
  ),
  (
    name: 'a border',
    placeOf: (tester) => borderBefore(tester, Day(2026, 12, 25)),
    way: const Offset(40, 0),
    cursor: SystemMouseCursors.resizeColumn,
    key: SettingKey.agendaDayWidth,
  ),
];

/// The mouse of a test with the hours or the border of a day of the agenda in
/// it.
final class SizeInHand extends MouseInHand {
  SizeInHand._(super.tester, super._mouse, this.start);

  /// Presses the button at [place], and does not move.
  static Future<SizeInHand> press(WidgetTester tester, Offset place) async {
    final mouse = await MouseInHand.press(tester, place);
    await tester.pump();
    return SizeInHand._(tester, mouse, place);
  }

  /// Where the button was pressed.
  final Offset start;

  /// Takes the mouse to [way] from where the button was pressed.
  Future<void> bringBy(Offset way) => bringMouseTo(start + way);

  /// Takes the mouse there too, and shows no frame of it.
  Future<void> slip(Offset way) => slipMouseTo(start + way);

  /// Lets the button go, and shows what comes of it.
  Future<void> drop() async {
    await release();
    await tester.pump();
  }
}
