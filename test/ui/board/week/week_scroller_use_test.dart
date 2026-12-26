import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/week/week_places.dart';

import '../../../support/cursor/places_of.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/pump/pump_tight_week.dart';

void main() {
  testWidgets('the wheel scrolls the days between the buttons, which stay', (
    tester,
  ) async {
    await pumpTightWeek(tester, openDay: measuredMonday);
    final monday = tabPlace(tester, measuredMonday);
    final buttons = [
      for (final part in ['weekPrevious', 'weekNext']) weekPlace(tester, part),
    ];

    await turnWheel(tester, monday.center, const Offset(0, 40));

    expect(tabPlace(tester, measuredMonday), monday.translate(-40, 0));
    expect(weekPlace(tester, 'dayIndicator'), tabPlace(tester, measuredMonday));
    expect([
      for (final part in ['weekPrevious', 'weekNext']) weekPlace(tester, part),
    ], buttons);
    // It stays where the person took it.
    await tester.pump(const Duration(seconds: 1));
    expect(tabPlace(tester, measuredMonday), monday.translate(-40, 0));
  });

  testWidgets('who sends a card to a tab finds it where it is seen', (
    tester,
  ) async {
    await pumpTightWeek(tester, openDay: measuredSunday);

    for (final day in [measuredMonday, measuredSunday]) {
      expect(placesOf(tester).slotOf(placeOfDay(day)), tabPlace(tester, day));
    }
    expectDayInSight(tester, measuredSunday);
  });

  testWidgets('Tab goes from a button through the seven days to the other, and '
      'shows each one whole', (tester) async {
    await pumpTightWeek(tester, openDay: measuredMonday);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);

    for (var index = 0; index < 7; index++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump();

      final focused = FocusManager.instance.primaryFocus!.rect;
      expect(focused, tabPlace(tester, measuredMonday.addDays(index)));
      expectDayInSight(tester, measuredMonday.addDays(index));
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus!.rect,
      weekPlace(tester, 'weekNext'),
    );
  });
}
