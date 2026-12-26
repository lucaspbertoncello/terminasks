import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/sample_task.dart';

/// Three tasks to do, one hour after the other, all with the same position, as
/// the ones of the routines that nobody touched.
final List<Task> _tasks = [
  for (var index = 0; index < 3; index++)
    sampleTask(id: 't$index').copyWith(
      startTime: () => ClockTime(9 + index, 0),
      endTime: ClockTime(10 + index, 0),
    ),
];

void main() {
  for (final (name, filter) in [
    ('', BoardFilter.empty),
    (', also inside a filter', BoardFilter.empty.withText('plantas')),
  ]) {
    testWidgets('dropped between two of the position that it has, it falls '
        'there and slides back with the others$name', (tester) async {
      final container = await pumpDay(tester, tasks: _tasks, filter: filter);
      final [first, second, _] = [
        for (final task in _tasks) topOf(tester, task.id),
      ];
      final hand = await CardInHand.take(tester, 't0');

      await hand.bringOver(TaskStatus.todo, 't1', above: 5);
      await hand.drop();
      await tester.pump(fallTime);
      expect(cardsIn(tester, TaskStatus.todo), ['t1', 't0', 't2']);
      await tester.pump(const Duration(milliseconds: 1));

      expect(isDragging(container), isFalse);
      expect(cardsIn(tester, TaskStatus.todo), ['t0', 't1', 't2']);
      expect(topOf(tester, 't0'), second);
      expect(topOf(tester, 't1'), first);
      await tester.pump(const Duration(milliseconds: 80));
      expect(topOf(tester, 't0'), inExclusiveRange(first, second));
      expect(topOf(tester, 't1'), inExclusiveRange(first, second));

      await settleDrop(tester);
      expect(topOf(tester, 't0'), first);
      expect(topOf(tester, 't1'), second);
      final saved = await pumpUntilDone(
        tester,
        () => container.read(tasksRepositoryProvider).find('t0'),
      );
      expect(saved, _tasks.first);
      expect(container.read(statusMessageProvider), isNull);
      expect(container.selected, 't0');
      expect(hasFocus(tester, cardPart('t0')), isTrue);
      expectAllLanded(tester, container);
    });
  }
}
