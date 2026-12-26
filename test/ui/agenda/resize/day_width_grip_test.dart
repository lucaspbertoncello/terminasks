import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../support/drag/mouse_in_hand.dart';
import '../../../support/drag/size_in_hand.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/look/agenda_state.dart';
import '../../../support/pump/pump_agenda.dart';

Finder _part(String key) => find.byKey(ValueKey(key));

/// Where the border before friday crosses the header.
Offset _inHeader(WidgetTester tester) => borderBefore(tester, _friday);

/// Where it crosses the first hour, which has no block.
Offset _inHours(WidgetTester tester) {
  final column = tester.getRect(_part('column:${_friday.code}'));
  return column.topLeft + const Offset(0, 20);
}

final Day _friday = Day(2026, 12, 25);

void main() {
  for (final (name, placeOf) in [('header', _inHeader), ('hours', _inHours)]) {
    testWidgets('in the $name the border of a day is grabbed 4 px to each side '
        'of its line', (tester) async {
      await pumpAgenda(tester, agendaState('agenda'));
      final border = placeOf(tester);
      final mouse = await addMouse(tester);

      for (final (by, isIt) in [
        (-4.5, false),
        (-3.5, true),
        (0.5, true),
        (4.5, true),
        (5.5, false),
      ]) {
        await mouse.moveTo(border + Offset(by, 0));
        await tester.pump();
        expect(
          cursorOfMouse() == SystemMouseCursors.resizeColumn,
          isIt,
          reason: '$by px from the line',
        );
      }
    });
  }

  testWidgets('the strips have no border to grab, nor does the last day', (
    tester,
  ) async {
    await pumpAgenda(tester, agendaState('agenda'));
    final mouse = await addMouse(tester);
    final x = _inHeader(tester).dx;
    final sunday = tester.getRect(_part('header:2026-12-27'));

    for (final place in [
      Offset(x, tester.getCenter(_part('anyTime')).dy),
      Offset(x, tester.getCenter(_part('late')).dy),
      sunday.centerRight - const Offset(2, 0),
      tester.getRect(_part('header:2026-12-21')).centerLeft,
    ]) {
      await mouse.moveTo(place);
      await tester.pump();
      expect(cursorOfMouse(), isNot(SystemMouseCursors.resizeColumn));
    }
    await mouse.moveTo(_inHeader(tester));
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.resizeColumn);
  });

  testWidgets('a block over the border takes the mouse', (tester) async {
    final state = agendaState('agenda');
    await pumpAgenda(tester, state);
    final friday = tester.getRect(_part('column:${_friday.code}'));
    final block = tester
        .widgetList<ColoredBox>(
          find.byWidgetPredicate((widget) {
            final key = widget.key;
            return key is ValueKey<String> && key.value.startsWith('block:');
          }),
        )
        .map((box) => tester.getRect(find.byWidget(box)))
        .firstWhere((rect) => (rect.left - friday.left).abs() < 4);
    final mouse = await addMouse(tester);

    await mouse.moveTo(Offset(friday.left + 3.5, block.center.dy));
    await tester.pump();
    expect(cursorOfMouse(), isNot(SystemMouseCursors.resizeColumn));

    await mouse.moveTo(Offset(friday.left + 0.5, block.center.dy));
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.resizeColumn);
  });

  testWidgets('a click on the border does not open the day', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);

    for (final by in [-3.5, 3.5]) {
      calls.clear();
      await tester.tapAt(
        _inHeader(tester) + Offset(by, 0),
        kind: PointerDeviceKind.mouse,
      );
      expect(calls, ['touched']);
    }
  });

  testWidgets('it asks for one change in each frame, the last one when the '
      'button is let go', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);
    final border = _inHeader(tester);
    final mouse = await MouseInHand.press(tester, border);
    calls.clear();

    await mouse.moveBy(const Offset(20, 0));
    await mouse.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(calls, ['hold resizeColumn', 'days 232 231 232 433 192 231 232']);

    calls.clear();
    await mouse.moveBy(const Offset(20, 0));
    await mouse.up();
    expect(calls, ['days 232 231 232 453 172 231 232', 'let go, changed']);
  });

  testWidgets('a pen drags the border too', (tester) async {
    final calls = <String>[];
    await pumpAgenda(tester, agendaState('agenda'), calls: calls);
    final pen = await MouseInHand.press(
      tester,
      _inHeader(tester),
      kind: PointerDeviceKind.stylus,
    );

    await pen.moveBy(const Offset(40, 0));
    await pen.up();

    expect(calls.last, 'let go, changed');
  });

  for (final (by, end) in [
    (1.0, 'let go, the same'),
    (2.0, 'let go, changed'),
  ]) {
    testWidgets('left $by px from where it was, it is $end', (tester) async {
      final calls = <String>[];
      await pumpAgenda(tester, agendaState('agenda'), calls: calls);
      final border = _inHeader(tester);
      final mouse = await MouseInHand.press(tester, border);

      await mouse.moveTo(border + const Offset(60, 0));
      await tester.pump();
      await mouse.moveTo(border + Offset(by, 0));
      await mouse.up();

      expect(calls.last, end);
    });
  }
}
