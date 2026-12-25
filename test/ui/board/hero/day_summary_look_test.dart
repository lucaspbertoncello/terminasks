import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/ui/board/hero/day_summary.dart';

import '../../../support/look/pump_and_compare.dart';
import '../../../support/look/today_look.dart';
import '../../../support/look/today_scene.dart';

/// The summary of [look] and everything inside it.
Set<String> _summaryParts(TodayLook look) {
  return look.parts.keys
      .where((path) => path == 'summary' || path.startsWith('summary/'))
      .toSet();
}

void main() {
  for (final tone in Tone.values) {
    for (final (state, day) in [
      ('board', Day(2026, 12, 24)),
      ('emptyDay', Day(2026, 12, 27)),
      ('boardSmallest', Day(2026, 12, 24)),
    ]) {
      testWidgets('is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state);
        final tasks = todayScene().tasks.where((task) => task.day == day);

        final differences = await pumpAndCompare(
          tester,
          look,
          DaySummary(progress: DayProgress(tasks)),
          at: 'summary',
          covers: _summaryParts(look),
          tone: tone,
        );

        expect(differences, isEmpty);
      });
    }
  }

  testWidgets('every part of the summary was compared', (tester) async {
    expect(_summaryParts(TodayLook.read('board')), hasLength(9));
  });
}
