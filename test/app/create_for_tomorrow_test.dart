import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/actions/task_actions_provider.dart';

import '../support/motion/day_scene.dart';
import '../support/motion/trip_scene.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_until_done.dart';
import '../support/pump/pump_week.dart';
import '../support/tasks/draft_of.dart';
import '../support/tasks/sample_task.dart';

void main() {
  testWidgets('creating a task for tomorrow makes the tab of tomorrow go up '
      'and come back', (tester) async {
    final container = await pumpDay(tester);
    final tomorrow = weekPart('day:${friday.code}');
    final rest = tester.getRect(tomorrow);

    await pumpUntilDone(
      tester,
      () => container
          .read(taskActionsProvider)
          .create(draftOf(sampleTask(), day: friday)),
    );
    await waitForDatabase(tester);
    expect(tester.getRect(tomorrow).top, rest.top);
    await tester.pump(const Duration(milliseconds: 46));

    expect(tester.getRect(tomorrow).top, lessThan(rest.top - 3));
    expect(tester.getRect(weekPart('day:${today.code}')).top, rest.top);
    await tester.pump(const Duration(milliseconds: 414));
    expect(tester.getRect(tomorrow), rest);
  });
}
