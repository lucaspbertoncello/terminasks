import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';

import '../pump/pump_agenda_day.dart';
import '../pump/pump_day.dart';
import 'mouse_in_hand.dart';

/// A quarter of an hour in the standard size of the agenda, in pixels.
const double quarterHeight = 11;

/// The block of the agenda that is dragged, or null.
AgendaDrag? agendaDragOf(WidgetTester tester) {
  return tester.container().read(agendaDragProvider);
}

/// Where the block that is dragged would be left: `2026-12-25 14:00-15:00`.
/// Null when none is.
String? agendaTargetOf(WidgetTester tester) {
  final drag = agendaDragOf(tester);
  return drag == null
      ? null
      : '${drag.day.code} ${drag.times.start}-${drag.times.end}';
}

/// The mouse of a test with a block of the agenda in it.
final class BlockInHand extends MouseInHand {
  BlockInHand._(super.tester, super._mouse, this.start);

  /// Presses the block of the task [id], on its title or at [press], and goes
  /// 6 px to the right with it.
  static Future<BlockInHand> take(
    WidgetTester tester,
    String id, {
    Offset? press,
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final hand = await BlockInHand.press(
      tester,
      press ?? tester.getCenter(agendaBlock(id, 'title')),
      kind: kind,
    );
    await hand.bringBy(const Offset(6, 0));
    return hand;
  }

  /// Presses the grip of the block of the task [id], and goes 6 px to the right
  /// with it.
  static Future<BlockInHand> stretch(WidgetTester tester, String id) {
    return take(tester, id, press: tester.getCenter(agendaBlock(id, 'grip')));
  }

  /// Presses the button at [place], and does not move.
  static Future<BlockInHand> press(
    WidgetTester tester,
    Offset place, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final mouse = await MouseInHand.press(tester, place, kind: kind);
    await tester.pump();
    return BlockInHand._(tester, mouse, place);
  }

  /// Where the button was pressed.
  final Offset start;

  /// Takes the mouse to [way] from where the button was pressed.
  Future<void> bringBy(Offset way) => bringMouseTo(start + way);

  /// Takes the mouse to the middle of [day], [down] pixels below where the
  /// button was pressed.
  Future<void> bringToDay(Day day, {double down = 0}) {
    final across = tester.getCenter(agendaDay(day)).dx;
    return bringMouseTo(Offset(across, start.dy + down));
  }

  /// Lets the block go, and lets the database answer.
  Future<void> drop() async {
    await release();
    await waitForDatabase(tester);
  }
}
