import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/check_mark.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/oracle/oracle_cards.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final (index, card) in oracleCards().indexed) {
    test('mark $index: ${card.task.id} has [${card.mark}]', () {
      expect(checkMark(card.task, now: card.now), card.mark);
    });
  }

  test('a done task is checked, even with a delay', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.done,
      lateFromDay: () => Day(2026, 12, 22),
    );

    expect(checkMark(task, now: DateTime(2026, 12, 24, 14, 36)), 'x');
  });
}
