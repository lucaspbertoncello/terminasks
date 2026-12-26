import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';

import '../support/drag/size_in_hand.dart';
import '../support/drag/size_of_agenda.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';

final Day _friday = Day(2026, 12, 25);
const Size _smallest = Size(980, 640);

double _sum(Iterable<double> widths) => widths.reduce((a, b) => a + b);

void main() {
  testWidgets('the border after thursday, 60 px on, widens it and narrows '
      'friday, moves no other day, and is saved once, when it is let go', (
    tester,
  ) async {
    await pumpAgendaDay(tester);
    final before = dayWidthsOf(tester);
    final hand = await SizeInHand.press(tester, borderBefore(tester, _friday));

    for (var by = 10; by <= 60; by += 10) {
      await hand.bringBy(Offset(by.toDouble(), 0));
      expect(dayWidthsOf(tester), [
        ...before.take(3),
        before[3] + by,
        before[4] - by,
        ...before.skip(5),
      ]);
    }
    expect(savedSettings(tester), isEmpty);

    await hand.drop();
    await tester.pump();
    expect(savedSettings(tester), [
      (SettingKey.agendaDayWidth, agendaSizeOf(tester).savedDayWidths),
    ]);
    expect(mayRestore(tester), isTrue);
  }, variant: onWindows);

  testWidgets('taken 60 px on and brought back, the days are as nobody dragged '
      'them, and there is nothing to restore', (tester) async {
    await pumpAgendaDay(tester);
    final hand = await SizeInHand.press(tester, borderBefore(tester, _friday));
    await hand.bringBy(const Offset(60, 0));
    expect(agendaSizeOf(tester).dayWidths, isNotNull);

    await hand.bringBy(Offset.zero);
    await hand.drop();

    expect(agendaSizeOf(tester).dayWidths, isNull);
    expect(mayRestore(tester), isFalse);
    expect(savedSettings(tester), isEmpty);
  }, variant: onWindows);

  testWidgets('in the smallest window two days that do not have 128 px in all '
      'give and take without a jump', (tester) async {
    final narrow = AgendaSize.standard.withDayWidths(const [
      144,
      144,
      144,
      50,
      70,
      144,
      144,
    ]);
    await pumpAgendaDay(
      tester,
      physicalSize: _smallest,
      overrides: [initialAgendaSizeProvider.overrideWithValue(narrow)],
    );
    final before = dayWidthsOf(tester);
    final [left, right] = before.sublist(3, 5);
    expect(left + right, lessThan(128));
    expect(right, greaterThan(64));
    final hand = await SizeInHand.press(tester, borderBefore(tester, _friday));

    for (final (by, wide) in [
      (-90.0, left),
      (3.0, left + 3),
      (90.0, left + right - 64),
      (-9.0, left),
    ]) {
      await hand.bringBy(Offset(by, 0));
      expect(dayWidthsOf(tester), [
        ...before.take(3),
        wide,
        left + right - wide,
        ...before.skip(5),
      ], reason: '$by px');
    }
    await hand.drop();
  }, variant: onWindows);

  testWidgets('in the smallest window six days get to 64 px, and all of it '
      'still fits', (tester) async {
    await pumpAgendaDay(tester, physicalSize: _smallest);
    final all = _sum(dayWidthsOf(tester));

    for (var day = 1; day < DateTime.daysPerWeek; day++) {
      final next = Day(2026, 12, 21).addDays(day);
      final hand = await SizeInHand.press(tester, borderBefore(tester, next));
      await hand.bringBy(const Offset(-900, 0));
      await hand.drop();
    }

    final widths = dayWidthsOf(tester);
    expect(widths.take(6), everyElement(64));
    expect(widths.last, greaterThan(64));
    expect(_sum(widths), all);
    expect(agendaHour(14), findsOneWidget);
  }, variant: onWindows);

  testWidgets('the widths are the same with another day open and in another '
      'week', (tester) async {
    await pumpAgendaDay(tester);
    final hand = await SizeInHand.press(tester, borderBefore(tester, _friday));
    await hand.bringBy(const Offset(-80, 0));
    await hand.drop();
    final widths = dayWidthsOf(tester);

    await openInAgenda(tester, Day(2026, 12, 22));
    expect(dayWidthsOf(tester), widths);

    await openInAgenda(tester, Day(2026, 12, 30));
    expect(dayWidthsOf(tester, monday: Day(2026, 12, 28)), widths);
  }, variant: onWindows);
}
