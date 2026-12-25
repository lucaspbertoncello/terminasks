import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_tasks.dart';
import '../../support/tasks/sample_task.dart';

DayProgress _progressOf(List<TaskStatus> statuses) {
  return DayProgress([
    for (final (index, status) in statuses.indexed)
      sampleTask(id: 't$index').copyWith(status: status),
  ]);
}

void main() {
  final rules = readOracleFile('task_rules.json') as Map<String, Object?>;
  final cases = oracleEntries(rules['progress']);

  test('there are 11 days of today app to compare with', () {
    expect(cases, hasLength(11));
  });

  for (final (index, entry) in cases.indexed) {
    final (total, done, doing) = (
      entry['total'],
      entry['done'],
      entry['doing'],
    );

    test('progress $index: $done done and $doing doing, of $total', () {
      final statuses = (entry['statuses'] as List<Object?>).map(oracleStatus);
      final progress = _progressOf(statuses.toList());

      expect(progress.total, total);
      expect(progress.done, done);
      expect(progress.doing, doing);
      expect(progress.open, entry['open']);
      expect(progress.percent, entry['percent']);
      expect(progress.doneCells, entry['doneCells']);
      expect(progress.reachedCells, entry['reachedCells']);
    });
  }

  test('one task under way fills a cell, however long the day is', () {
    final progress = _progressOf([
      TaskStatus.doing,
      ...List.filled(39, TaskStatus.todo),
    ]);

    expect(progress.percent, 1);
    expect(progress.doneCells, 0);
    expect(progress.reachedCells, 1);
  });

  test('a task under way never goes past the last cell', () {
    final progress = _progressOf([
      TaskStatus.doing,
      ...List.filled(39, TaskStatus.done),
    ]);

    expect(progress.doneCells, progressBarCells);
    expect(progress.reachedCells, progressBarCells);
  });

  test('is equal to the one of another day with the same counts', () {
    final (todo, doing, done) = (
      TaskStatus.todo,
      TaskStatus.doing,
      TaskStatus.done,
    );
    final progress = _progressOf([todo, doing, done]);

    expect(progress, _progressOf([done, todo, doing]));
    expect(progress.hashCode, _progressOf([done, todo, doing]).hashCode);
    expect(progress, isNot(_progressOf([todo, todo, doing, done])));
    expect(progress, isNot(_progressOf([done, doing, done])));
    expect(progress, isNot(_progressOf([todo, doing, doing])));
    expect(progress, isNot(_progressOf([todo, todo, done])));
  });

  test('shows its counts when written', () {
    expect(
      '${_progressOf([TaskStatus.doing, TaskStatus.done, TaskStatus.done])}',
      'DayProgress(total: 3, done: 2, doing: 1)',
    );
  });
}
