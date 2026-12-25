import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_week.dart';

void main() {
  testWidgets('a click on a tab asks for its day', (tester) async {
    final asked = <Day>[];
    await pumpWeek(tester, measuredWeek(onOpen: asked.add));

    await tester.tap(weekPart('day:2026-12-26'));
    await tester.tap(weekPart('day:2026-12-24'));

    expect(asked, [Day(2026, 12, 26), measuredDay]);
  });

  testWidgets('the arrows ask for a week before and a week after', (
    tester,
  ) async {
    final asked = <Day>[];
    await pumpWeek(
      tester,
      measuredWeek(openDay: Day(2026, 12, 27), onOpen: asked.add),
    );

    await tester.tap(weekPart('weekPrevious'));
    await tester.tap(weekPart('weekNext'));

    expect(asked, [Day(2026, 12, 20), Day(2027, 1, 3)]);
  });

  testWidgets('the week is that of the open day, from Monday to Sunday', (
    tester,
  ) async {
    await pumpWeek(tester, measuredWeek(openDay: Day(2027, 1, 1)));

    for (final code in ['2026-12-28', '2027-01-03']) {
      expect(weekPart('day:$code'), findsOneWidget);
    }
    expect(weekPart('day:2026-12-27'), findsNothing);
    expect(weekPart('day:2027-01-04'), findsNothing);
  });

  testWidgets('a tab is read with what is open and late on its day', (
    tester,
  ) async {
    await pumpWeek(tester, measuredWeek());

    expect(
      find.bySemanticsLabel(
        'quinta-feira, 24 de dezembro, 9 em aberto, 2 atrasadas',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('segunda-feira, 21 de dezembro'),
      findsOneWidget,
    );
  });

  testWidgets('only the tab of the open day is marked', (tester) async {
    await pumpWeek(tester, measuredWeek(openDay: Day(2026, 12, 26)));

    for (var day = 21; day <= 27; day++) {
      expect(
        tester.getSemantics(weekPart('day:2026-12-$day')),
        isSemantics(hasToggledState: true, isToggled: day == 26),
        reason: '$day',
      );
    }
  });

  testWidgets('the arrows are read by what they do', (tester) async {
    await pumpWeek(tester, measuredWeek());

    expect(
      tester.getSemantics(weekPart('weekPrevious')),
      isSemantics(label: 'semana anterior', isButton: true),
    );
    expect(
      tester.getSemantics(weekPart('weekNext')),
      isSemantics(label: 'próxima semana', isButton: true),
    );
  });

  testWidgets('the keyboard goes from left to right, and Enter asks', (
    tester,
  ) async {
    final asked = <Day>[];
    await pumpWeek(tester, measuredWeek(onOpen: asked.add));

    for (var stop = 0; stop < 9; stop++) {
      await pressTab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    }

    expect(asked, [
      Day(2026, 12, 17),
      for (var day = 21; day <= 27; day++) Day(2026, 12, day),
      Day(2026, 12, 31),
    ]);
  });

  testWidgets('a tab, an arrow and the marker have round corners', (
    tester,
  ) async {
    await pumpWeek(tester, measuredWeek());

    for (final part in ['day:2026-12-21', 'weekNext', 'dayIndicator']) {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: weekPart(part),
              matching: find.byType(DecoratedBox),
              matchRoot: true,
            )
            .first,
      );
      expect(
        (box.decoration as BoxDecoration).borderRadius,
        BorderRadius.circular(4),
        reason: part,
      );
    }
  });

  testWidgets('a week with nothing open has no dot', (tester) async {
    await pumpWeek(tester, measuredWeek(marks: const {}));

    expect(weekPart('dot'), findsNothing);
    expect(weekPart('day:2026-12-24'), findsOneWidget);
  });
}
