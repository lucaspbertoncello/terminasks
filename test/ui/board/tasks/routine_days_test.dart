import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/tasks/day_marks_provider.dart';
import 'package:terminasks/ui/board/tasks/day_progress_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  final today = Day(2026, 12, 24);

  test('the progress counts a day that nobody touched, and the mark of the '
      'week does not', () async {
    final container = await boardContainer(
      tasks: [sampleTask()],
      parts: [samplePart()],
      categories: [waterCategory],
    );
    await boardLoaded(container);

    final progress = container.read(dayProgressProvider);
    expect(progress.total, 2);
    expect(progress.done, 0);
    expect(container.read(dayMarksProvider), {
      today: (openCount: 1, lateCount: 0),
    });
  });

  test('a routine that starts on the Wednesday is not there before', () async {
    final wednesday = Day(2026, 12, 23);
    final container = await boardContainer(
      parts: [samplePart(sinceDay: wednesday)],
      categories: [waterCategory],
    );
    await boardLoaded(container);

    for (var date = 21; date <= 27; date++) {
      final day = Day(2026, 12, date);
      container.read(openDayProvider.notifier).open(day);

      expect(
        container.read(dayTasksProvider).value,
        hasLength(day.isBefore(wednesday) ? 0 : 1),
        reason: '$day',
      );
    }
  });
}
