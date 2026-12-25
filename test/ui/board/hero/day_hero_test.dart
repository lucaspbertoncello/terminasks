import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/hero/day_date.dart';

import '../../../support/clock/running_clock.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';

Finder _part(String name) => find.byKey(ValueKey(name));

void main() {
  testWidgets('shows the open day and what it adds up to', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [
        sampleTask(),
        sampleTask(id: 't2').copyWith(day: Day(2026, 12, 25)),
        sampleTask(id: 't3')
            .copyWith(day: Day(2026, 12, 25), status: TaskStatus.done),
      ],
    );
    expect(find.text('quinta-feira'), findsOneWidget);
    expect(find.text('0 de 1'), findsOneWidget);

    container.read(openDayProvider.notifier).open(Day(2026, 12, 25));
    await tester.pump();

    expect(find.text('sexta-feira'), findsOneWidget);
    expect(find.text('1 de 2'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('at each second only the clock is drawn again', (tester) async {
    await pumpDay(tester, readNow: runningClock(tester));
    final date = tester.widget(find.byType(DayDate));
    expect(find.text(':00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));

    expect(find.text(':01'), findsOneWidget);
    expect(tester.widget(find.byType(DayDate)), same(date));
  });

  testWidgets('the screen reader finds the summary by its name', (
    tester,
  ) async {
    await pumpDay(tester);

    expect(find.semantics.byLabel('Resumo do dia'), findsOne);
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('the date, the summary and the filters are on whole pixels at '
        '$pixelRatio', (tester) async {
      await pumpDay(tester, pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(_part('date')).topLeft & Size.zero,
        tester.getRect(_part('summary')).topLeft & Size.zero,
        tester.getRect(_part('filter:category')),
        tester.getRect(_part('search')),
        tester.getRect(_part('column:todo')),
      ], pixelRatio);
    });
  }
}
