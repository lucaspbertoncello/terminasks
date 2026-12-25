import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/motion/day_flight_path.dart';

import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_week.dart';

const Duration _instant = Duration(milliseconds: 1);

/// The count that the column of what is to do shows.
String? _count(WidgetTester tester) {
  final text = find.descendant(
    of: find.descendant(
      of: columnOf(TaskStatus.todo),
      matching: find.byKey(const ValueKey('count')),
    ),
    matching: find.byType(Text),
  );
  return tester.widget<Text>(text).data;
}

/// Expects the copy of `t1`, which left [card] for [goal], to be as when [part]
/// of its way is gone.
void _expectFlying(WidgetTester tester, Rect card, Rect goal, double part) {
  final (:by, :scale, :degrees, :opacity) = departurePose(card, goal, part);
  final corners = [
    for (final corner in [Offset.zero, card.size.bottomRight(Offset.zero)])
      tester.renderObject<RenderBox>(flyingCopy('t1')).localToGlobal(corner),
  ];
  expect(
    (corners.first + corners.last) / 2,
    offsetMoreOrLessEquals(card.center + by, epsilon: 0.5),
  );
  final diagonal = corners.last - corners.first;
  final whole = card.size.bottomRight(Offset.zero);
  expect(diagonal.distance / whole.distance, closeTo(scale, 0.002));
  expect(
    (diagonal.direction - whole.direction) * 180 / pi,
    closeTo(degrees, 0.05),
  );
  expect(seenThroughFades(tester, flyingCopy('t1')), closeTo(opacity, 0.002));
}

void main() {
  testWidgets('the card of a task that goes to another day of the week flies '
      'to the middle of its tab, lifted and as it was', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    final card = tester.getRect(cardPart('t1'));
    final tab = tester.getRect(weekPart('day:${today.code}'));

    await depart(tester, container);

    _expectFlying(tester, card, tab, 0);
    for (final (step, part) in [(0.25, 0.25), (0.25, 0.5), (0.4, 0.9)]) {
      await tester.pump(dayFlight * step);
      _expectFlying(tester, card, tab, part);
      final copy = tester.widget<TaskCardView>(
        find.ancestor(
          of: flyingCopy('t1'),
          matching: find.byType(TaskCardView),
        ),
      );
      expect(copy.isLifted, isTrue);
      expect(copy.task.status, TaskStatus.todo);
    }
  });

  testWidgets('until it gets there, the card keeps its place without being '
      'seen, and then the others close it and the tab jumps', (tester) async {
    final container = await pumpTwoTasks(tester, day: saturday);
    final (first, second) = (slotOf(tester, 't1'), slotOf(tester, 't2'));
    final tab = tester.getTopLeft(weekPart('day:${today.code}')).dy;

    await depart(tester, container);
    await tester.pump(dayFlight - const Duration(milliseconds: 10));

    _expectFlying(
      tester,
      first,
      tester.getRect(weekPart('day:${today.code}')),
      650 / 660,
    );
    expect(isVeiled(tester, cardPart('t1')), isTrue);
    expect(slotOf(tester, 't1'), first);
    expect(tester.getRect(cardPart('t2')), second);
    expect(_count(tester), '2');

    await tester.pump(const Duration(milliseconds: 10) + _instant);

    expect(flyingCopy('t1'), findsNothing);
    expect(cardPart('t1'), findsNothing);
    expect(_count(tester), '1');
    expect(tester.getRect(cardPart('t2')), second);
    await tester.pump(const Duration(milliseconds: 46));
    expect(topOf(tester, 't2'), inExclusiveRange(first.top, second.top));
    expect(
      tester.getTopLeft(weekPart('day:${today.code}')).dy,
      lessThan(tab - 2),
    );
    await tester.pump(wholeFlight);
    expect(topOf(tester, 't2'), first.top);
    expect(tester.getTopLeft(weekPart('day:${today.code}')).dy, tab);
    expect(container.selected, isNull);
    expectAllLanded(tester, container);
  });

  for (final (day, arrow) in [
    (Day(2026, 12, 30), 'weekPrevious'),
    (Day(2026, 12, 16), 'weekNext'),
  ]) {
    testWidgets('from ${day.code}, a task of today flies to the arrow of the '
        'week where it is, which does not jump', (tester) async {
      final container = await pumpTwoTasks(tester, day: day);
      final card = tester.getRect(cardPart('t1'));
      final goal = tester.getRect(weekPart(arrow));

      await depart(tester, container);
      await tester.pump(dayFlight * 0.9);

      _expectFlying(tester, card, goal, 0.9);
      await tester.pump(dayFlight * 0.1 + _instant);
      expect(cardPart('t1'), findsNothing);
      await tester.pump(const Duration(milliseconds: 46));
      expect(tester.getRect(weekPart(arrow)), goal);
      await tester.pump(wholeFlight);
      expectAllLanded(tester, container);
    });
  }
}
