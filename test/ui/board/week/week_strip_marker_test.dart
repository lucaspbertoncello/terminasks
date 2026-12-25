import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/ground_of.dart';
import '../../../support/pump/pump_week.dart';

final Finder _marker = find.byKey(const ValueKey('dayIndicator'));

void main() {
  testWidgets('the marker is the accent behind the open tab', (tester) async {
    await pumpWeek(tester, measuredWeek());

    expect(tester.getRect(_marker), _tabOf(tester, '2026-12-24'));
    expect(groundOf(tester, _marker), clayPalette(Tone.dark).accent);
  });

  testWidgets('it slides to another day of the same week', (tester) async {
    await pumpWeek(tester, measuredWeek());
    final from = tester.getRect(_marker).left;

    await pumpWeek(tester, measuredWeek(openDay: Day(2026, 12, 26)));
    await tester.pump(const Duration(milliseconds: 60));

    final to = _tabOf(tester, '2026-12-26').left;
    expect(tester.getRect(_marker).left, inExclusiveRange(from, to));
    // At 160 ms: past the time of the colors, and the marker is still going.
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getRect(_marker).left, lessThan(to));
    await tester.pump(const Duration(milliseconds: 201));
    expect(tester.getRect(_marker), _tabOf(tester, '2026-12-26'));
  });

  testWidgets('it is in the new place at once when the week changes', (
    tester,
  ) async {
    await pumpWeek(tester, measuredWeek());

    await pumpWeek(tester, measuredWeek(openDay: Day(2026, 12, 31)));

    expect(tester.getRect(_marker), _tabOf(tester, '2026-12-31'));
  });

  testWidgets('it does not slide when today changes', (tester) async {
    final open = Day(2026, 12, 26);
    await pumpWeek(tester, measuredWeek(openDay: open));

    // The star leaves a tab before the open one, which moves it.
    await pumpWeek(tester, measuredWeek(openDay: open, today: Day(2027, 1, 1)));

    expect(tester.getRect(_marker), _tabOf(tester, '2026-12-26'));
  });

  testWidgets('it does not slide when the strip gets compact', (tester) async {
    await pumpWeek(tester, measuredWeek());

    await pumpWeek(tester, measuredWeek(isCompact: true));

    expect(tester.getRect(_marker), _tabOf(tester, '2026-12-24'));
  });

  testWidgets('with reduced motion it does not slide', (tester) async {
    await pumpWeek(tester, measuredWeek(), isMotionReduced: true);

    await pumpWeek(
      tester,
      measuredWeek(openDay: Day(2026, 12, 26)),
      isMotionReduced: true,
    );
    await tester.pump();

    expect(tester.getRect(_marker), _tabOf(tester, '2026-12-26'));
  });
}

Rect _tabOf(WidgetTester tester, String code) {
  return tester.getRect(find.byKey(ValueKey('day:$code')));
}
