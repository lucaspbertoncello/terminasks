import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/week_strip.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_week.dart';

const List<String> _codes = [
  '2026-12-21',
  '2026-12-22',
  '2026-12-23',
  '2026-12-24',
  '2026-12-25',
  '2026-12-26',
  '2026-12-27',
];

void main() {
  for (final isCompact in [false, true]) {
    for (final (name, openDay) in [
      ('with today', measuredDay),
      ('of another week', Day(2027, 1, 7)),
    ]) {
      testWidgets('the width told is the one drawn, $name, '
          '${isCompact ? 'compact' : 'whole'}', (tester) async {
        await pumpWeek(
          tester,
          measuredWeek(openDay: openDay, isCompact: isCompact),
        );

        final told = WeekStrip.width(
          plainMetrics,
          hasToday: openDay == measuredDay,
          isCompact: isCompact,
        );
        final drawn =
            tester.getRect(weekPart('weekNext')).right -
            tester.getRect(weekPart('weekPrevious')).left;
        expect(told, moreOrLessEquals(drawn, epsilon: 1));
      });
    }
  }

  testWidgets('compact, it has only the numbers and the dots', (tester) async {
    await pumpWeek(tester, measuredWeek(isCompact: true));

    expect(find.textContaining('seg'), findsNothing);
    expect(find.textContaining('qui'), findsNothing);
    expect(find.text('21'), findsOneWidget);
    // Today keeps its star.
    expect(find.text('*'), findsOneWidget);
    expect(weekPart('dot'), findsNWidgets(3));
  });

  testWidgets('compact, it takes at most 380 px', (tester) async {
    await pumpWeek(tester, measuredWeek(isCompact: true));

    final width =
        tester.getRect(weekPart('weekNext')).right -
        tester.getRect(weekPart('weekPrevious')).left;
    expect(width, lessThanOrEqualTo(380));
  });

  testWidgets('compact, a tab has 0.6 ch at each side', (tester) async {
    await pumpWeek(tester, measuredWeek(isCompact: true));

    final tab = tester.getRect(weekPart('day:2026-12-21'));
    final number = tester.getRect(find.text('21'));
    // 5.4 px, moved to a whole one.
    expect(number.left - tab.left, moreOrLessEquals(5, epsilon: 0.01));
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    for (final isCompact in [false, true]) {
      testWidgets('what is painted fills whole pixels at $pixelRatio, '
          '${isCompact ? 'compact' : 'whole'}', (tester) async {
        await pumpWeek(
          tester,
          measuredWeek(isCompact: isCompact),
          pixelRatio: pixelRatio,
        );

        expectWholePixels([
          for (final part in [
            'weekPrevious',
            'weekNext',
            'dayIndicator',
            for (final code in _codes) 'day:$code',
          ])
            tester.getRect(weekPart(part)),
          for (final dot in weekPart('dot').evaluate())
            tester.getRect(find.byWidget(dot.widget)),
        ], pixelRatio);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
