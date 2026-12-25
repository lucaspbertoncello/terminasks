import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pump/pump_week.dart';

/// The parts of the strip in [look], from `weekPrevious` to `weekNext`.
Set<String> _weekParts(TodayLook look) {
  return look.parts.keys
      .where((path) => path.startsWith('week') || path.startsWith('day'))
      .toSet();
}

/// Where the strip starts, the same in every state: not all of them measured
/// its arrows.
Rect _stripPlace() => TodayLook.read('board').parts['weekPrevious']!.rect;

void main() {
  for (final tone in Tone.values) {
    for (final (state, openDay) in [
      ('board', measuredDay),
      // A Sunday, away from today.
      ('emptyDay', Day(2026, 12, 27)),
    ]) {
      testWidgets('is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state);
        await pumpLook(
          tester,
          look,
          measuredWeek(openDay: openDay),
          at: _stripPlace(),
          tone: tone,
        );

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: _weekParts(look).contains,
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
        measuredWeek(),
        at: _stripPlace(),
        tone: tone,
      );
      final mouse = await addMouse(tester);

      for (final part in ['day:2026-12-25', 'weekPrevious']) {
        await mouse.moveTo(tester.getCenter(find.byKey(ValueKey(part))));
        await tester.pumpAndSettle();
        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path == part || path.startsWith('$part/'),
        );

        expect(differences, isEmpty);
      }
    });
  }

  testWidgets('every part of the strip was compared', (tester) async {
    expect(_weekParts(TodayLook.read('board')), hasLength(27));
    expect(_weekParts(TodayLook.read('emptyDay')), hasLength(25));
  });
}
