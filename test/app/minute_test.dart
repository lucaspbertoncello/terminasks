import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../support/clock/moved_clock.dart';
import '../support/drag/card_in_hand.dart';
import '../support/motion/last_minute.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/sample_task.dart';

/// `t1`, an extreme one due at 10:00, and `t2`, due at 23:00, at 07:00 of their
/// day.
Future<(ProviderContainer, MovedClock)> _pumpMorning(WidgetTester tester) {
  return pumpLastMinute(
    tester,
    start: DateTime(2026, 12, 24, 7),
    tasks: [
      sampleTask().copyWith(
        status: TaskStatus.doing,
        priority: TaskPriority.extreme,
      ),
      sampleTask(id: 't2').copyWith(
        status: TaskStatus.doing,
        position: 1,
        endTime: ClockTime(23, 0),
      ),
    ],
  );
}

/// What the card of the task [id] says, from the first text to the last.
List<String> _textsOf(WidgetTester tester, String id) {
  final texts = find.descendant(
    of: cardPart(id),
    matching: find.byType(RichText),
  );
  return [
    for (final text in tester.widgetList<RichText>(texts))
      text.text.toPlainText(),
  ];
}

void main() {
  final arrangements = <(String, Future<void> Function(WidgetTester tester))>[
    ('on the board', (_) async {}),
    ('with the form open', openNewTask),
    (
      'with a card in the hand',
      (tester) async {
        final hand = await CardInHand.take(tester, 't2');
        addTearDown(hand.release);
      },
    ),
  ];
  for (final (name, arrange) in arrangements) {
    testWidgets('$name the deadline of a card changes with the minute', (
      tester,
    ) async {
      final (_, clock) = await _pumpMorning(tester);
      await arrange(tester);
      final before = _textsOf(tester, 't1');

      await clock.pass(tester, DateTime(2026, 12, 24, 10, 30));
      await tester.pump();

      expect(_textsOf(tester, 't1'), isNot(before));
    });
  }

  testWidgets('at each second only what counts them changes', (tester) async {
    final (_, clock) = await _pumpMorning(tester);
    await clock.pass(tester, DateTime(2026, 12, 24, 9, 59, 10));
    await tester.pump();
    final (burning, calm) = (_textsOf(tester, 't1'), _textsOf(tester, 't2'));

    clock.time = DateTime(2026, 12, 24, 9, 59, 11);
    await tester.pump(const Duration(seconds: 1));

    expect(_textsOf(tester, 't1'), isNot(burning));
    expect(_textsOf(tester, 't2'), calm);
  });
}
