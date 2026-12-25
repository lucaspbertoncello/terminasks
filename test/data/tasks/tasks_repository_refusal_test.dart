import 'dart:io';

import 'package:drift/drift.dart' show CouldNotRollBackException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/guard_write.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/sample_rows.dart';
import '../../support/tasks/sample_task.dart';

/// More tasks than a database with no room to grow can take.
const int _tooMany = 200;

AppDatabase _openInBackground() {
  final folder = Directory.systemTemp.createTempSync('terminasks-refusal-');
  addTearDown(() => folder.deleteSync(recursive: true));
  return openAppDatabase(
    File('${folder.path}/terminasks.sqlite'),
    now: () => savedMoment,
  );
}

/// A task with the longest description.
Task _longTask(int index) {
  return sampleTask(id: 'long $index')
      .copyWith(description: 'a' * maxTaskDescriptionLength);
}

void main() {
  final today = Day(2026, 12, 24);
  final yesterday = Day(2026, 12, 23);

  for (final (place, open) in [
    ('in memory', () => AppDatabase(NativeDatabase.memory())),
    ('in the background', _openInBackground),
  ]) {
    group(place, () {
      late AppDatabase database;
      late TasksRepository tasks;

      setUp(() {
        database = open();
        addTearDown(database.close);
        tasks = TasksRepository(database, now: () => savedMoment);
      });

      test('a full disk refuses a task and keeps the ones before', () async {
        await fillDisk(database);
        final added = <Task>[];
        Future<void> addMany() async {
          for (var index = 0; index < _tooMany; index++) {
            await tasks.add(_longTask(index));
            added.add(_longTask(index));
          }
        }

        await expectLater(addMany(), throwsA(isWriteFailure(isDiskFull: true)));
        expect(added, isNotEmpty);
        expect(await tasks.ofDay(today), unorderedEquals(added));
      });

      test('a full disk moves none of the tasks left behind', () async {
        final left = [
          for (var index = 0; index < _tooMany; index++)
            sampleTask(id: 't$index').copyWith(day: yesterday),
        ];
        await database.transaction(() async {
          for (final task in left) {
            await tasks.add(task);
          }
        });
        await fillDisk(database);

        await expectLater(
          tasks.rollOverTo(today),
          throwsA(isWriteFailure(isDiskFull: true)),
        );
        expect(await tasks.ofDay(yesterday), unorderedEquals(left));
        expect(await tasks.ofDay(today), isEmpty);

        await freeDisk(database);
        expect(await tasks.rollOverTo(today), hasLength(_tooMany));
      });

      test('a full disk that undoes a transaction by itself', () async {
        await fillDisk(database);
        Object? error;
        Future<void> addAllOrNone() async {
          try {
            await database.transaction(() async {
              for (var index = 0; index < _tooMany; index++) {
                await insertRow(database, 'tasks', {
                  ...taskRow,
                  'id': 'long $index',
                  'description': 'a' * maxTaskDescriptionLength,
                  'category_id': null,
                  'note_id': null,
                });
              }
            });
          } on Exception catch (caught) {
            error = caught;
            rethrow;
          }
        }

        await expectLater(
          guardWrite(addAllOrNone),
          throwsA(isWriteFailure(isDiskFull: true)),
        );
        expect(error, isA<CouldNotRollBackException>());
        expect(await tasks.ofDay(today), isEmpty);

        await freeDisk(database);
        await tasks.add(sampleTask());
        expect(await tasks.ofDay(today), [sampleTask()]);
      });

      test('a category that does not exist is not a full disk', () async {
        await expectLater(
          tasks.add(sampleTask().copyWith(categoryId: () => 'missing')),
          throwsA(isWriteFailure(isDiskFull: false)),
        );
        expect(await tasks.ofDay(today), isEmpty);
      });

      test('a refused change leaves the task as it was', () async {
        await tasks.add(sampleTask());

        await expectLater(
          tasks.save(sampleTask().copyWith(categoryId: () => 'missing')),
          throwsA(isWriteFailure(isDiskFull: false)),
        );
        expect(await tasks.ofDay(today), [sampleTask()]);
      });

      test('a refused deletion keeps the task', () async {
        await tasks.add(sampleTask());
        await database.customStatement(
          'CREATE TRIGGER refusal BEFORE DELETE ON tasks '
          "BEGIN SELECT RAISE(ABORT, 'refused'); END",
        );

        await expectLater(
          tasks.delete(sampleTask().id),
          throwsA(isWriteFailure(isDiskFull: false)),
        );
        expect(await tasks.ofDay(today), [sampleTask()]);
      });
    });
  }
}
