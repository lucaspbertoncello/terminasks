import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';

import '../support/drag/card_in_hand.dart';
import '../support/input/click_on.dart';
import '../support/look/today_scene.dart';
import '../support/motion/flying_cards.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';

// The letters are lighter than this, and the board, its lines and the shadows,
// darker.
const double _letters = 0.1;

final Day _longAgo = Day(2026, 1, 20);

/// The task `books`, late since [day] and with [priority].
Task _lateSince(Day day, TaskPriority priority) {
  return todayScene().tasks
      .singleWhere((task) => task.id == 'books')
      .copyWith(priority: priority, dueDay: day, lateFromDay: () => day);
}

/// Shows [tasks] in the smallest window, without their notes: the link of one
/// takes the deadline down to where the card beside has letters.
Future<void> _pump(WidgetTester tester, List<Task> tasks) {
  return pumpDay(
    tester,
    tasks: [for (final task in tasks) task.copyWith(noteId: () => null)],
    categories: todayScene().categories,
    physicalSize: const Size(980, 640),
  );
}

/// How many pixels of the deadline on [card] are seen past its right edge, from
/// [away] pixels of it on. The deadline does go past it.
Future<int> _inkPast(WidgetTester tester, Finder card, {int away = 0}) async {
  final due = tester.getRect(
    find.descendant(of: card, matching: find.byKey(const ValueKey('due'))),
  );
  final first = tester.getRect(card).right.ceil() + away;
  expect(due.right, greaterThan(first + 1));
  final photo = await capturePixels(tester);
  return [
    for (var x = first; x < due.right; x++)
      ...photo.column(x).sublist(due.top.floor(), due.bottom.ceil()),
  ].where((color) => color.computeLuminance() > _letters).length;
}

void main() {
  for (final (name, priority, isAsToday) in [
    ('a card shows', TaskPriority.high, greaterThan(0)),
    ('only an extreme card hides', TaskPriority.extreme, 0),
  ]) {
    testWidgets('in the smallest window, $name what of its deadline goes past '
        'its border', (tester) async {
      await _pump(tester, [
        for (final task in todayScene().tasks)
          task.id == 'books' ? task.copyWith(priority: priority) : task,
      ]);

      expect(await _inkPast(tester, cardPart('books')), isAsToday);
    }, variant: onWindows);

    testWidgets('$name it also while it is dragged', (tester) async {
      await _pump(tester, [_lateSince(_longAgo, priority)]);
      final hand = await CardInHand.take(tester, 'books');
      await hand.bringTo(const Offset(490, 400));
      await tester.pump(const Duration(seconds: 1));

      // Past the line around what is lifted.
      expect(await _inkPast(tester, draggedCopy, away: 3), isAsToday);
      await hand.drop();
      await settleDrop(tester);
    }, variant: onWindows);

    testWidgets('$name it also while its copy flies', (tester) async {
      // The other late ones keep their column, and all of them narrow.
      await _pump(tester, [
        for (final task in todayScene().tasks)
          if (task.id != 'books') task,
        _lateSince(_longAgo, priority),
      ]);
      await clickOn(tester, cardPart('books', 'move'));
      await waitForDatabase(tester);
      await tester.pump(const Duration(milliseconds: 200));

      final copy = flyingCopy('books');
      expect(await _inkPast(tester, copy, away: 3), isAsToday);
      await landCopy(tester, 'books');
    }, variant: onWindows);
  }
}
