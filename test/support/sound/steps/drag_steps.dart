import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../drag/card_in_hand.dart';
import '../../pump/pump_columns.dart';
import '../../pump/pump_week.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `drag`. The last one ends with the card still in
/// the hand.
final MomentSteps dragStepsInARow = {
  'dragSamePlace': const MomentStep(_takeAndDrop),
  'dragCancelled': const MomentStep(_giveUp),
  'dragToDoing': MomentStep(dragCard('budget', TaskStatus.doing)),
  'dragToDone': MomentStep(dragCard('budget', TaskStatus.done)),
  'dragExtremeToDone': MomentStep(dragCard('essay', TaskStatus.done)),
  'dragFromDone': MomentStep(dragCard('run', TaskStatus.doing)),
  'dragAheadToDoing': MomentStep(
    dragCard('bike', TaskStatus.doing),
    before: click(weekPart('day:${Day(2026, 12, 26).code}')),
  ),
  'dragStart': const MomentStep(_take),
};

/// Takes the card of the task [id] and drops it in the middle of the column of
/// [status].
MomentAct dragCard(String id, TaskStatus status) {
  return (tester) async {
    final hand = await CardInHand.take(tester, id);
    await hand.bringTo(tester.getCenter(columnOf(status)));
    await hand.drop();
  };
}

Future<void> _takeAndDrop(WidgetTester tester) async {
  final hand = await CardInHand.take(tester, 'budget');
  await hand.drop();
}

Future<void> _giveUp(WidgetTester tester) async {
  final hand = await CardInHand.take(tester, 'budget');
  await hand.bringTo(tester.getCenter(columnOf(TaskStatus.done)));
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await hand.release();
}

Future<void> _take(WidgetTester tester) => CardInHand.take(tester, 'lesson');
