import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_tight_week.dart';

void main() {
  testWidgets('a strip that fits takes its own width, and nothing scrolls', (
    tester,
  ) async {
    await pumpTightWeek(
      tester,
      openDay: measuredSunday,
      width: double.infinity,
    );
    final whole = weekPlace(tester, 'weekNext').right - 20;
    final sunday = tabPlace(tester, measuredSunday);

    await pumpTightWeek(tester, openDay: measuredSunday, width: whole);

    expect(weekPlace(tester, 'weekPrevious').left, 20);
    expect(weekPlace(tester, 'weekNext').right, 20 + whole);
    expect(tabPlace(tester, measuredSunday), sunday);
    expect(tabPlace(tester, measuredMonday).left, 53);
  });

  testWidgets('in a tight room the two buttons stay at its sides, and the open '
      'day is whole in sight between them', (tester) async {
    for (var index = 0; index < 7; index++) {
      await tester.pumpWidget(const SizedBox());
      await pumpTightWeek(tester, openDay: measuredMonday.addDays(index));

      expect(weekPlace(tester, 'weekPrevious').left, 20);
      expect(weekPlace(tester, 'weekNext').right, 20 + tightRoom);
      expectDayInSight(tester, measuredMonday.addDays(index));
      expect(
        weekPlace(tester, 'dayIndicator'),
        tabPlace(tester, measuredMonday.addDays(index)),
      );
    }
  });

  testWidgets('the days slide to another one that opens, with the marker', (
    tester,
  ) async {
    await pumpTightWeek(tester, openDay: measuredMonday);
    final start = tabPlace(tester, measuredMonday).left;

    await pumpTightWeek(tester, openDay: measuredSunday);
    await tester.pump();
    expect(tabPlace(tester, measuredMonday).left, start);
    await tester.pump(const Duration(milliseconds: 180));
    final halfway = tabPlace(tester, measuredMonday).left;
    await tester.pump(const Duration(milliseconds: 170));
    final late = tabPlace(tester, measuredMonday).left;
    await tester.pump(const Duration(milliseconds: 20));

    final end = tabPlace(tester, measuredMonday).left;
    expect(halfway, allOf(lessThan(start), greaterThan(end)));
    expect(late, allOf(lessThan(halfway), greaterThanOrEqualTo(end)));
    expectDayInSight(tester, measuredSunday);
    await tester.pump(const Duration(seconds: 1));
    expect(tabPlace(tester, measuredMonday).left, end);
    expect(weekPlace(tester, 'dayIndicator'), tabPlace(tester, measuredSunday));
  });

  testWidgets('with motion reduced they are there at once', (tester) async {
    await pumpTightWeek(tester, openDay: measuredMonday, isMotionReduced: true);

    await pumpTightWeek(tester, openDay: measuredSunday, isMotionReduced: true);

    expectDayInSight(tester, measuredSunday);
    final sunday = tabPlace(tester, measuredSunday);
    await tester.pump(const Duration(seconds: 1));
    expect(tabPlace(tester, measuredSunday), sunday);
  });

  testWidgets('another week and another room show the open day in their first '
      'frame', (tester) async {
    await pumpTightWeek(tester, openDay: measuredMonday, isMotionReduced: true);

    await pumpTightWeek(
      tester,
      openDay: measuredMonday.addDays(-1),
      isMotionReduced: true,
    );
    expectDayInSight(tester, measuredMonday.addDays(-1));

    await pumpTightWeek(
      tester,
      openDay: measuredMonday.addDays(-1),
      width: 250,
      isMotionReduced: true,
    );
    expectDayInSight(tester, measuredMonday.addDays(-1), width: 250);

    await pumpTightWeek(
      tester,
      openDay: measuredMonday.addDays(-1),
      width: 1000,
      isMotionReduced: true,
    );
    expect(tabPlace(tester, measuredMonday.addDays(-7)).left, 53);
  });

  testWidgets('another week stops the days that were sliding', (tester) async {
    await pumpTightWeek(tester, openDay: measuredMonday);
    await pumpTightWeek(tester, openDay: measuredSunday);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await pumpTightWeek(tester, openDay: measuredMonday.addDays(7));
    await tester.pump(const Duration(seconds: 1));

    expectDayInSight(tester, measuredMonday.addDays(7));
  });
}
