import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/dragged_times.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../support/oracle/oracle_agenda.dart';
import '../../support/oracle/oracle_tasks.dart';

void main() {
  final moves = oracleAgenda('moves');
  final stretches = oracleAgenda('stretches');

  test('there are 11 moves and 8 stretches of today app to compare with', () {
    expect(moves, hasLength(11));
    expect(stretches, hasLength(8));
  });

  for (final move in moves) {
    final from = (move['from'] as num).toDouble();
    final length = move['length'] as int;

    test('a block of $length minutes moved to $from', () {
      final times = movedTimes((start: 0, end: length), toMinute: from);

      expect(
        times,
        TaskTimes(oracleTime(move['start']), oracleTime(move['end'])),
      );
    });
  }

  for (final stretch in stretches) {
    final start = stretch['start'] as int;
    final to = (stretch['to'] as num).toDouble();

    test('a block that starts at $start stretched to $to', () {
      final times = stretchedTimes((
        start: start,
        end: start + 15,
      ), toMinute: to);

      expect(times.start?.minuteOfDay, start);
      expect(times.end, oracleTime(stretch['end']));
    });
  }
}
