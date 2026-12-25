import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';

void main() {
  // The day of the clock is a Thursday, 24.
  for (final (character, from, to) in [
    ('[', Day(2026, 12, 24), Day(2026, 12, 23)),
    (']', Day(2026, 12, 31), Day(2027, 1, 1)),
    ('{', Day(2026, 12, 24), Day(2026, 12, 17)),
    ('}', Day(2026, 12, 24), Day(2026, 12, 31)),
    ('1', Day(2026, 12, 24), Day(2026, 12, 21)),
    ('4', Day(2026, 12, 21), Day(2026, 12, 24)),
    // Of the week that is open, and not of the one of today.
    ('7', Day(2026, 12, 30), Day(2027, 1, 3)),
    ('t', Day(2026, 11, 3), Day(2026, 12, 24)),
  ]) {
    testWidgets('$character opens $to from $from', (tester) async {
      final container = await pumpDay(tester);
      container.read(openDayProvider.notifier).open(from);
      await waitForDatabase(tester);

      expect(await pressCharacter(tester, character), isTrue);
      await waitForDatabase(tester);

      expect(container.read(openDayProvider), to);
    }, variant: onWindows);
  }

  testWidgets('a held ] goes on through the days', (tester) async {
    final container = await pumpDay(tester);
    const key = LogicalKeyboardKey.bracketRight;

    await tester.sendKeyDownEvent(key, character: ']');
    await tester.sendKeyRepeatEvent(key, character: ']');
    await tester.sendKeyRepeatEvent(key, character: ']');
    await tester.sendKeyUpEvent(key);
    await waitForDatabase(tester);

    expect(container.read(openDayProvider), Day(2026, 12, 27));
  }, variant: onWindows);

  testWidgets('a held 1 opens its day once', (tester) async {
    final container = await pumpDay(tester);
    const key = LogicalKeyboardKey.digit1;

    await tester.sendKeyDownEvent(key, character: '1');
    container.read(openDayProvider.notifier).open(Day(2026, 12, 24));
    expect(await tester.sendKeyRepeatEvent(key, character: '1'), isTrue);
    await tester.sendKeyUpEvent(key);
    await waitForDatabase(tester);

    expect(container.read(openDayProvider), Day(2026, 12, 24));
  }, variant: onWindows);
}
