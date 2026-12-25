import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/card/task_card.dart';

import '../../../support/clock/running_clock.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';

const Duration _second = Duration(seconds: 1);

/// An extreme task of today that ends at [end].
Task _extreme(String id, ClockTime end) {
  return sampleTask(id: id).copyWith(
    startTime: () => ClockTime(14, 0),
    endTime: end,
    priority: TaskPriority.extreme,
  );
}

/// What the card of the task [id] says of its deadline.
String _dueOf(WidgetTester tester, String id) {
  final line = tester.widget<RichText>(
    find.descendant(of: cardPart(id, 'due'), matching: find.byType(RichText)),
  );
  return line.text.toPlainText();
}

/// The card of the task [id] as it was last drawn.
Widget _drawn(WidgetTester tester, String id) {
  return tester.widget(
    find.ancestor(of: cardPart(id), matching: find.byType(TaskCard)),
  );
}

void main() {
  testWidgets('each second moves the counts and the clock, and leaves the '
      'ordinary cards alone', (tester) async {
    await pumpDay(
      tester,
      tasks: [
        _extreme('lit', ClockTime(15, 0)),
        _extreme('over', ClockTime(14, 30)),
        sampleTask(id: 'ordinary'),
      ],
      readNow: runningClock(tester),
    );
    final ordinary = _drawn(tester, 'ordinary');
    expect(_dueOf(tester, 'lit'), endsWith('T−00:24:00'));
    expect(_dueOf(tester, 'over'), endsWith('T+00:06:00'));
    expect(find.text(':00'), findsOneWidget);

    await tester.pump(_second);

    expect(_dueOf(tester, 'lit'), endsWith('T−00:23:59'));
    expect(_dueOf(tester, 'over'), endsWith('T+00:06:01'));
    expect(find.text(':01'), findsOneWidget);
    expect(_drawn(tester, 'ordinary'), same(ordinary));
  });

  testWidgets('a count goes through the deadline', (tester) async {
    await pumpDay(
      tester,
      tasks: [_extreme('lit', ClockTime(14, 37))],
      readNow: runningClock(tester),
    );

    final counts = <String>[];
    await tester.pump(const Duration(seconds: 58));
    for (var second = 0; second < 3; second++) {
      await tester.pump(_second);
      counts.add(_dueOf(tester, 'lit').split(' ').last);
    }

    expect(counts, ['T−00:00:01', 'T+00:00:00', 'T+00:00:01']);
  });

  testWidgets('an ordinary card follows the minutes', (tester) async {
    await pumpDay(
      tester,
      tasks: [
        sampleTask().copyWith(
          startTime: () => ClockTime(14, 38),
          endTime: ClockTime(15, 0),
        ),
      ],
      readNow: runningClock(tester),
    );
    expect(_dueOf(tester, 't1'), endsWith('em 2 min'));

    await tester.pump(const Duration(minutes: 1));

    expect(_dueOf(tester, 't1'), endsWith('em 1 min'));
  });
}
