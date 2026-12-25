import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/tasks/day_marks_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/look/today_scene.dart';

void main() {
  test('marks the days of the week on screen, empty while it loads', () async {
    final scene = todayScene();
    final container = await boardContainer(
      categories: scene.categories,
      tasks: scene.tasks,
    );
    expect(container.read(dayMarksProvider), isEmpty);

    await boardLoaded(container);
    expect(container.read(dayMarksProvider), {
      Day(2026, 12, 24): (openCount: 9, lateCount: 2),
      Day(2026, 12, 25): (openCount: 1, lateCount: 0),
      Day(2026, 12, 26): (openCount: 2, lateCount: 0),
    });

    container.read(openDayProvider.notifier).open(Day(2026, 12, 31));
    expect(container.read(dayMarksProvider), isEmpty);

    await boardLoaded(container);
    expect(container.read(dayMarksProvider), {
      Day(2026, 12, 30): (openCount: 1, lateCount: 0),
    });
  });

  test('opening another day of the week tells no one', () async {
    final scene = todayScene();
    final container = await boardContainer(
      categories: scene.categories,
      tasks: scene.tasks,
    );
    await boardLoaded(container);
    var tellings = 0;
    container.listen(dayMarksProvider, (_, _) => tellings++);

    container.read(openDayProvider.notifier).open(Day(2026, 12, 25));
    await pumpEventQueue();

    expect(tellings, 0);
  });
}
