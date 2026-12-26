import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../drag/block_in_hand.dart';
import '../../drag/size_in_hand.dart';
import '../../pump/pump_agenda_day.dart';
import '../moment_acts.dart';
import '../test_moments.dart';

/// The moments of the group `agenda` that change a task or the size, but for
/// the ones that depend on how many times the mouse stops along the way. The
/// last one ends with the block still in the hand.
final MomentSteps agendaTaskStepsInARow = {
  'agendaRestoreNone': MomentStep(press('0'), before: press('v')),
  'agendaTaller': MomentStep(press('+')),
  'agendaRestore': MomentStep(press('0'), before: press('+')),
  'agendaDragSame': const MomentStep(_takeAndDrop),
  'agendaDragCancelled': const MomentStep(_giveUp),
  'agendaForward': MomentStep(
    pressShifted(LogicalKeyboardKey.arrowRight),
    before: _select('budget'),
  ),
  'agendaBox': MomentStep(click(agendaBlock('budget', 'box'))),
  'agendaComplete': MomentStep(
    press('x'),
    before: inOrder([_select('budget'), press('x')]),
  ),
  'agendaCompleteExtreme': MomentStep(press('x'), before: _select('essay')),
  'agendaReopen': MomentStep(press('x'), before: _select('run')),
  'agendaDayWidth': MomentStep(
    _drag((tester) => borderBefore(tester, Day(2026, 12, 25)), _toTheSide),
  ),
  'agendaHourHeight': MomentStep(_drag(onTheHours, _down)),
  'agendaDragStart': MomentStep(
    _take,
    before: inOrder([_select('budget'), press('x')]),
  ),
};

/// Selects the task [id], which in the agenda the focus alone does not.
MomentAct _select(String id) {
  return (tester) async {
    tester.container().read(selectedTaskProvider.notifier).select(id);
    await tester.pump();
  };
}

const Offset _toTheSide = Offset(60, 0);
const Offset _down = Offset(0, 30);

/// Drags the size that is grabbed at [placeOf] by [way].
MomentAct _drag(Offset Function(WidgetTester tester) placeOf, Offset way) {
  return (tester) async {
    final hand = await SizeInHand.press(tester, placeOf(tester));
    await hand.bringBy(way);
    await hand.drop();
  };
}

/// Takes the block of `budget`, a little to the side and down.
Future<BlockInHand> _take(WidgetTester tester) async {
  final title = tester.getCenter(agendaBlock('budget', 'title'));
  final hand = await BlockInHand.press(tester, title);
  await hand.bringBy(const Offset(6, 2));
  return hand;
}

Future<void> _takeAndDrop(WidgetTester tester) async {
  final hand = await _take(tester);
  await hand.drop();
}

Future<void> _giveUp(WidgetTester tester) async {
  final hand = await _take(tester);
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await hand.release();
}
