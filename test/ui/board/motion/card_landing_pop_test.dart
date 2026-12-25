import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/input/click_on.dart';
import '../../../support/motion/box_scale_of.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

void main() {
  for (final (part, status, scale) in [
    ('box', TaskStatus.done, greaterThan(1.05)),
    ('move', TaskStatus.doing, 1.0),
  ]) {
    testWidgets('the box of a card that lands in ${status.code} '
        '${status == TaskStatus.done ? 'pops' : 'stays'}', (tester) async {
      await pumpDay(tester, tasks: tasksInARow(TaskStatus.todo, 1));
      await clickOn(tester, cardPart('task0', part));
      await waitForDatabase(tester);
      expect(boxScaleOf(tester, 'task0'), 1);

      await landCopy(tester, 'task0');
      expect(boxScaleOf(tester, 'task0'), scale);

      await tester.pump(const Duration(milliseconds: 301));
      await tester.pump();
      expect(boxScaleOf(tester, 'task0'), 1);
    });
  }
}
