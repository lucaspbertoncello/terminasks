import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/week/week_strip.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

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

        final told = _toldWidth(
          hasToday: openDay == measuredDay,
          isCompact: isCompact,
        );
        final drawn =
            tester.getRect(_part('weekNext')).right -
            tester.getRect(_part('weekPrevious')).left;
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
    expect(_part('dot'), findsNWidgets(3));
  });

  testWidgets('compact, it takes at most 380 px', (tester) async {
    await pumpWeek(tester, measuredWeek(isCompact: true));

    final width =
        tester.getRect(_part('weekNext')).right -
        tester.getRect(_part('weekPrevious')).left;
    expect(width, lessThanOrEqualTo(380));
  });

  testWidgets('compact, a tab has 0.6 ch at each side', (tester) async {
    await pumpWeek(tester, measuredWeek(isCompact: true));

    final tab = tester.getRect(_part('day:2026-12-21'));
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
            tester.getRect(_part(part)),
          for (final dot in _part('dot').evaluate())
            tester.getRect(find.byWidget(dot.widget)),
        ], pixelRatio);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

Finder _part(String name) => find.byKey(ValueKey(name));

double _toldWidth({required bool hasToday, required bool isCompact}) {
  final metrics = TerminalThemeData(
    tone: Tone.dark,
    pixelRatio: 1,
    isMotionReduced: false,
  ).metrics;
  return WeekStrip.width(metrics, hasToday: hasToday, isCompact: isCompact);
}
