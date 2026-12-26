import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_pane.dart';
import 'package:terminasks/ui/agenda/item/agenda_item.dart';

import '../support/drag/block_in_hand.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

/// Writes down the task of each item of the agenda that is built from now on,
/// for the first time too, until the test ends.
List<String> _watchItems() {
  final built = <String>[];
  debugOnRebuildDirtyWidget = (element, _) {
    final widget = element.widget;
    if (widget is AgendaItem) {
      built.add(widget.spot.task.id);
    } else if (widget is AgendaPane) {
      built.add('the whole agenda');
    }
  };
  addTearDown(() => debugOnRebuildDirtyWidget = null);
  return built;
}

void main() {
  testWidgets('of 60 blocks only the one in the hand is built again, and only '
      'when it jumps', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('noon', start: 12, end: 14),
        for (var index = 0; index < 59; index++)
          sampleTask(id: 'other$index').copyWith(
            day: Day(2026, 12, 24 + index % 4),
            dueDay: Day(2026, 12, 24 + index % 4),
            startTime: () => ClockTime(15 + index % 8, 0),
            endTime: ClockTime(16 + index % 8, 0),
          ),
      ],
    );
    final built = _watchItems();
    final hand = await BlockInHand.take(tester, 'noon');
    await tester.pump();
    expect(built.toSet(), {'noon'});

    built.clear();
    for (var step = 0; step < 5; step++) {
      await hand.bringBy(Offset(10.0 + step, step.toDouble()));
    }
    expect(built, isEmpty);

    await hand.bringBy(const Offset(0, 7));
    expect(built, ['noon']);
    await hand.bringToDay(Day(2026, 12, 25), down: 7);
    expect(built, ['noon', 'noon']);
    await hand.loseMouse();
  }, variant: onWindows);
}
