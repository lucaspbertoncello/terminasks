import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/tasks/sample_task.dart';

double? _positionOf(Object? json) => (json as num?)?.toDouble();

void main() {
  final rules = readOracleFile('task_rules.json') as Map<String, Object?>;
  final between = oracleEntries(rules['between']);
  final top = oracleEntries(rules['top']);

  test('there are 6 gaps and 4 columns of today app to compare with', () {
    expect(between, hasLength(6));
    expect(top, hasLength(4));
  });

  for (final (index, entry) in between.indexed) {
    final before = _positionOf(entry['before']);
    final after = _positionOf(entry['after']);

    test('between $index: $before and $after', () {
      expect(positionBetween(before, after), entry['result']);
    });
  }

  for (final (index, entry) in top.indexed) {
    test('top $index: ${entry['positions']}', () {
      final others = [
        for (final (index, position)
            in (entry['positions'] as List<Object?>).indexed)
          sampleTask(id: 'o$index').copyWith(position: _positionOf(position)),
      ];

      expect(placeOnTop(sampleTask(), others).position, entry['result']);
    });
  }

  group('placeOnTop', () {
    final task = sampleTask().copyWith(position: -5);

    test('does not count the task itself', () {
      expect(placeOnTop(task, [task]), task.copyWith(position: 0));
    });

    test('goes above another one of the same day and status', () {
      final other = sampleTask(id: 't2').copyWith(position: 3);

      expect(placeOnTop(task, [task, other]), task.copyWith(position: 2));
    });

    test('does not count the ones of another day or status', () {
      final others = [
        sampleTask(id: 't2').copyWith(position: 3, day: Day(2026, 12, 25)),
        sampleTask(id: 't3').copyWith(position: 3, status: TaskStatus.doing),
      ];

      expect(placeOnTop(task, others).position, 0);
    });
  });
}
