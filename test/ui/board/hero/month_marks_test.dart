import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/hero/month_marks_provider.dart';

import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/input/click_on.dart';
import '../../../support/pump/pump_calendar.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';

final Day _december = Day(2026, 12, 1);
final Day _january = Day(2027, 1, 1);

/// A stream of the database ends in real time.
Future<void> _letStreamsEnd(WidgetTester tester) async {
  await tester.runAsync(pumpEventQueue);
  await settleCalendar(tester);
}

void main() {
  testWidgets('the dots of a month are read only while the calendar shows it', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      overrides: [watchedTasksRepository()],
    );
    final repository =
        container.read(tasksRepositoryProvider) as WatchedTasksRepository;
    expect(repository.asked, isNot(contains(_december)));

    await clickOnDate(tester);
    expect(repository.asked, contains(_december));
    expect(repository.letGo, isNot(contains(_december)));

    await clickOn(tester, calendarPart('next'));
    await settleCalendar(tester);
    await _letStreamsEnd(tester);
    expect(repository.asked, contains(_january));
    expect(repository.letGo, contains(_december));
    expect(container.read(monthMarksProvider(_december).exists), isFalse);

    await clickOnDate(tester);
    await _letStreamsEnd(tester);
    expect(repository.letGo, contains(_january));
    expect(container.read(monthMarksProvider(_january).exists), isFalse);
  });

  testWidgets('the first and the last day of the month have their dots', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    final last = Day(2026, 12, 31);
    // One at a time: what reads the board answers between the two.
    for (final (id, day) in [('t1', _december), ('t2', last)]) {
      await tester.runAsync(
        () => container
            .read(tasksRepositoryProvider)
            .add(sampleTask(id: id).copyWith(day: day)),
      );
      await waitForDatabase(tester);
    }

    await clickOnDate(tester);

    for (final (day, number) in [(_december, 1), (last, 31)]) {
      expect(
        tester.getSemantics(calendarDay(day)),
        isSemantics(label: '$number de dezembro, 1 em aberto'),
      );
      expect(
        find.descendant(
          of: calendarDay(day),
          matching: find.byKey(const ValueKey('dot')),
        ),
        findsOne,
      );
    }
  });

  testWidgets('a task saved while it is open gets its dot', (tester) async {
    final container = await pumpDay(tester);
    await clickOnDate(tester);
    final day = Day(2026, 12, 15);
    expect(
      tester.getSemantics(calendarDay(day)),
      isSemantics(label: '15 de dezembro'),
    );

    await tester.runAsync(
      () => container
          .read(tasksRepositoryProvider)
          .add(sampleTask().copyWith(day: day)),
    );
    await settleCalendar(tester);

    expect(
      tester.getSemantics(calendarDay(day)),
      isSemantics(label: '15 de dezembro, 1 em aberto'),
    );
  });
}
