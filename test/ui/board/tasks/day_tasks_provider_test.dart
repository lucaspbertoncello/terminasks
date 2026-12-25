import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  test('has only the tasks of the open day', () async {
    final today = sampleTask(id: 'today');
    final tomorrow = sampleTask(id: 'tomorrow')
        .copyWith(day: Day(2026, 12, 25));
    final container = await boardContainer(tasks: [today, tomorrow]);
    await boardLoaded(container);
    expect(container.read(dayTasksProvider).value, [today]);

    container.read(openDayProvider.notifier).open(Day(2026, 12, 25));
    expect(container.read(dayTasksProvider).value, [tomorrow]);

    container.read(openDayProvider.notifier).open(Day(2026, 12, 26));
    expect(container.read(dayTasksProvider).value, isEmpty);
  });
}
