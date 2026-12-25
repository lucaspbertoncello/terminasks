import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/repeat_task.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/sample_rows.dart';
import '../../support/tasks/sample_draft.dart';
import '../../support/tasks/sample_task.dart';

/// Asks for a change once, as soon as the tasks are read and before who reads
/// them gets the rows.
final class _ChangeInTheMiddle extends QueryInterceptor {
  /// The change, or null when it was already asked for.
  void Function()? ask;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final rows = await super.runSelect(executor, statement, args);
    final ask = this.ask;
    if (ask != null && statement.contains('FROM "tasks"')) {
      this.ask = null;
      // In the zone of the read, drift would take it for a part of it.
      Zone.root.run(ask);
    }
    return rows;
  }
}

QueryExecutor _openInBackground() {
  final folder = Directory.systemTemp.createTempSync('terminasks-read-');
  addTearDown(() => folder.deleteSync(recursive: true));
  return NativeDatabase.createInBackground(
    File('${folder.path}/terminasks.sqlite'),
    setup: waitWhenBusy,
  );
}

void main() {
  for (final (place, open) in [
    ('in memory', NativeDatabase.memory),
    ('in the background', _openInBackground),
  ]) {
    test('a change in the middle of a read never gives a mixture, '
        '$place', () async {
      final middle = _ChangeInTheMiddle();
      final database = AppDatabase(open().interceptWith(middle));
      addTearDown(database.close);
      await insertRow(database, 'categories', {...categoryRow, 'id': 'c2'});
      final routines = RoutinesRepository(database, now: () => savedMoment);
      final tasks = TasksRepository(database, now: () => savedMoment);
      await tasks.add(sampleTask());
      final decided = repeatTask(
        sampleTask(),
        sampleDraft(),
        Weekdays.everyDay,
        routineId: 'r1',
        partId: 'p1',
        today: Day(2026, 12, 24),
      );
      if (decided == null) {
        fail('Nothing was decided');
      }
      final change = decided.change;
      final before = {sampleTask()};
      final after = {
        ...change.updated,
        for (var date = 25; date <= 27; date++)
          occurrenceOf(change.parts.single, Day(2026, 12, date)),
      };
      final applied = Completer<void>();
      middle.ask = () => applied.complete(routines.apply(change));

      final seen = <Set<Task>>[];
      await for (final list in tasks.watchBetween(
        Day(2026, 12, 21),
        Day(2026, 12, 27),
      )) {
        seen.add(list.toSet());
        if (list.length == after.length) {
          break;
        }
      }
      await applied.future;

      expect(seen, [before, after]);
    });
  }
}
