import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_cursor.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _tenth = Duration(milliseconds: 100);

int? _placeOf(ProviderContainer container) {
  return container.read(cardDragProvider)?.place;
}

/// How far the area that scrolls in [axis] around [part] went.
double _scrolled(WidgetTester tester, Finder part, Axis axis) {
  final scrolls = find.descendant(
    of: part,
    matching: find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == axis,
    ),
  );
  return tester.state<ScrollableState>(scrolls.first).position.pixels;
}

/// How far the cards of the long column went down.
double _scrolledDown(WidgetTester tester) {
  return _scrolled(tester, columnOf(TaskStatus.doing), Axis.vertical);
}

void main() {
  testWidgets('near the end of a column its cards scroll at 600 px each '
      'second, with the mouse still, and the frame goes along', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 30),
    );
    final column = tester.getRect(columnOf(TaskStatus.doing));
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringMouseTo(Offset(column.center.dx, column.bottom - 80));
    await tester.pump(_tenth);
    expect(_scrolledDown(tester), 0);
    final place = _placeOf(container)!;

    await hand.bringMouseTo(Offset(column.center.dx, column.bottom - 40));
    await tester.pump(_tenth);
    expect(_scrolledDown(tester), 60);
    await tester.pump(_tenth * 4);
    expect(_scrolledDown(tester), 300);
    expect(_placeOf(container), greaterThan(place + 1));

    await hand.bringMouseTo(column.center);
    final rest = _scrolledDown(tester);
    await tester.pump(_tenth);
    expect(_scrolledDown(tester), rest);
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('the mouse that comes back to the edge scrolls on from where '
      'the column is', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 30));
    final column = tester.getRect(columnOf(TaskStatus.doing));
    final edge = Offset(column.center.dx, column.bottom - 40);
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringMouseTo(edge);
    await tester.pump(_tenth * 5);
    await hand.bringMouseTo(column.center);
    await tester.pump(_tenth);
    expect(_scrolledDown(tester), 300);

    await hand.bringMouseTo(edge);
    expect(_scrolledDown(tester), 300);
    await tester.pump(_tenth);
    expect(_scrolledDown(tester), 360);
    await hand.drop();
    await settleDrop(tester);
  });

  for (final (name, end) in [
    ('dropped', (WidgetTester _, CardInHand hand) => hand.drop()),
    (
      'let go with Esc',
      (WidgetTester tester, CardInHand _) =>
          tester.sendKeyEvent(LogicalKeyboardKey.escape),
    ),
  ]) {
    testWidgets('once the card is $name, the column stops', (tester) async {
      await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 30));
      final column = tester.getRect(columnOf(TaskStatus.doing));
      final hand = await CardInHand.take(tester, 'task0');
      await hand.bringMouseTo(Offset(column.center.dx, column.bottom - 40));
      await tester.pump(_tenth);
      expect(_scrolledDown(tester), 60);

      await end(tester, hand);
      await tester.pump(const Duration(seconds: 1));

      expect(_scrolledDown(tester), 60);
      await hand.release();
      await settleDrop(tester);
    }, variant: onWindows);
  }

  testWidgets('at the top it scrolls back until the start, and stops '
      'there', (tester) async {
    await pumpDay(tester, tasks: tasksInARow(TaskStatus.doing, 30));
    final column = tester.getRect(columnOf(TaskStatus.doing));
    await turnWheel(tester, column.center, const Offset(0, 90));
    expect(_scrolledDown(tester), 90);
    final hand = await CardInHand.take(tester, 'task3');

    await hand.bringMouseTo(Offset(column.center.dx, column.top + 30));
    await tester.pump(_tenth);
    expect(_scrolledDown(tester), 30);
    await tester.pump(_tenth);
    expect(_scrolledDown(tester), 0);
    // The cards make room, and then the one under the mouse ends what it does.
    for (var second = 0; second < 3; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(tester.hasRunningAnimations, isFalse);

    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('near the sides the board scrolls, and the frame goes to the '
      'column that comes under the mouse', (tester) async {
    await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
      physicalSize: const Size(720, 700),
    );
    final board = find.byKey(const ValueKey('board'));
    final room = tester.getRect(board);
    double scrolled() => _scrolled(tester, board, Axis.horizontal);
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringMouseTo(Offset(room.right - 30, room.center.dy));
    await tester.pump(_tenth);
    expect(scrolled(), greaterThan(0));
    await tester.pump(const Duration(seconds: 1));
    expect(cardsIn(tester, TaskStatus.done), ['task0']);

    await hand.bringMouseTo(Offset(room.left + 30, room.center.dy));
    await tester.pump(_tenth);
    await tester.pump(const Duration(seconds: 1));
    expect(scrolled(), 0);
    expect(cardsIn(tester, TaskStatus.todo), contains('task0'));
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('the wheel scrolls while a card is dragged, and the frame goes '
      'to what is then under the mouse', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 30),
    );
    final column = tester.getRect(columnOf(TaskStatus.doing));
    final hand = await CardInHand.take(tester, 'task0');
    await hand.bringMouseTo(column.center);
    final place = _placeOf(container)!;

    final wheel = TestPointer(5, PointerDeviceKind.mouse)..hover(column.center);
    await tester.sendEventToBinding(wheel.scroll(const Offset(0, 400)));
    await tester.pump(const Duration(seconds: 1));

    expect(_placeOf(container), greaterThan(place + 1));
    await hand.drop();
    await settleDrop(tester);
  });

  testWidgets('a column that fits does not scroll', (tester) async {
    await pumpCursor(tester);
    final column = tester.getRect(columnOf(TaskStatus.doing));
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringMouseTo(Offset(column.center.dx, column.bottom - 20));
    await tester.pump(const Duration(seconds: 1));

    expect(tester.hasRunningAnimations, isFalse);
    expect(shownOf(tester, 'task1'), slotOf(tester, 'task1'));
    await hand.drop();
    await settleDrop(tester);
  });
}
