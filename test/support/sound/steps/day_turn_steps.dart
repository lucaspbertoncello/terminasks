import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../clock/moved_clock.dart';
import '../../motion/last_minute.dart';
import '../../pump/pump_week.dart';
import '../../tasks/sample_task.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `dayTurn`: midnight strikes on the board.
final MomentSteps dayTurnSteps = {
  'turn': _turnOf([_milk, _mail, _bread]),
  'turnNone': _turnOf([_bread]),
  'turnAway': _turnOf([
    _milk,
    _mail,
    _bread,
  ], before: click(weekPart('day:${Day(2026, 12, 23).code}'))),
  'turnInForm': _turnOf([_milk, _mail, _bread], before: press('n')),
};

final Task _milk = sampleTask(id: 'milk');

final Task _mail = sampleTask(id: 'mail').copyWith(
  status: TaskStatus.doing,
  startTime: () => ClockTime(10, 0),
  endTime: ClockTime(11, 0),
);

final Task _bread = sampleTask(id: 'bread')
    .copyWith(status: TaskStatus.done, doneOnDay: () => Day(2026, 12, 24));

MomentStep _turnOf(List<Task> tasks, {MomentAct? before}) {
  late MovedClock clock;
  return MomentStep(
    (tester) async {
      await strike(tester, clock);
      await settleTurn(tester);
      await letNoticesLeave(tester);
    },
    before: before,
    open: (tester, sounds) async {
      (_, clock) = await pumpLastMinute(
        tester,
        tasks: tasks,
        playSound: sounds.play,
      );
    },
  );
}
