import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_and_compare.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pump/pump_date.dart';

/// The date of [look] and everything inside it.
Set<String> _dateParts(TodayLook look) {
  return look.parts.keys
      .where((path) => path == 'date' || path.startsWith('date/'))
      .toSet();
}

void main() {
  for (final tone in Tone.values) {
    for (final (state, day) in [
      ('board', null),
      // A day that is not today: it has no `hoje`, and is 1 px lower.
      ('emptyDay', Day(2026, 12, 27)),
    ]) {
      testWidgets('is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state);

        final differences = await pumpAndCompare(
          tester,
          look,
          measuredDate(day: day, onPressed: () {}),
          at: 'date',
          covers: _dateParts(look),
          tone: tone,
        );

        expect(differences, isEmpty);
      });
    }

    testWidgets('is the one of today under the mouse, in ${tone.code}', (
      tester,
    ) async {
      final look = TodayLook.read('hover');
      await pumpLook(
        tester,
        look,
        measuredDate(onPressed: () {}),
        at: look.parts['date']!.rect,
        tone: tone,
      );
      Future<List<String>> compare() => lookDifferences(
        tester,
        look,
        tone: tone,
        covers: _dateParts(look).contains,
      );
      expect(await compare(), isNotEmpty);

      final date = find.byKey(const ValueKey('date'));
      await (await addMouse(tester)).moveTo(tester.getCenter(date));
      await tester.pumpAndSettle();

      expect(await compare(), isEmpty);
    });
  }

  testWidgets('every part of the date was compared', (tester) async {
    expect(_dateParts(TodayLook.read('board')), hasLength(7));
    expect(_dateParts(TodayLook.read('emptyDay')), hasLength(6));
  });
}
