import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository.dart';
import 'package:terminasks/data/database/app_database.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/sample_rows.dart';

/// A task of [categoryRow], with no note.
final SampleRow _task = {...taskRow, 'note_id': null};

/// A day of the fixed task [routineRow], saved with [categoryRow].
final SampleRow _fixedDay = {..._task, 'routine_id': 'routine-1'};

/// A part of [routineRow], with no note.
final SampleRow _part = {...routineVersionRow, 'note_id': null};

void main() {
  late AppDatabase database;
  late CategoriesRepository categories;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    categories = CategoriesRepository(database, now: () => savedMoment);
    await insertRow(database, 'categories', categoryRow);
  });
  tearDown(() => database.close());

  Future<bool> isUsed() => categories.isUsed('category-1');

  test('one that only another category has is not used', () async {
    await insertRow(database, 'categories', {
      ...categoryRow,
      'id': 'category-2',
      'name': 'kitchen',
      'name_key': 'kitchen',
      'position': 1,
    });
    await insertRows(database, {
      'routines': routineRow,
      'routine_versions': {..._part, 'category_id': 'category-2'},
    });
    await insertRow(database, 'tasks', {..._task, 'category_id': 'category-2'});

    expect(await isUsed(), isFalse);
  });

  test('a task uses it', () async {
    await insertRow(database, 'tasks', _task);

    expect(await isUsed(), isTrue);
  });

  test('a saved day of a fixed task uses it', () async {
    await insertRows(database, {'routines': routineRow, 'tasks': _fixedDay});

    expect(await isUsed(), isTrue);
  });

  test('a part of a fixed task uses it, even when it has ended', () async {
    await insertRows(database, {
      'routines': routineRow,
      'routine_versions': {
        ..._part,
        'since_day': '2026-11-01',
        'until_day': '2026-11-30',
      },
    });

    expect(await isUsed(), isTrue);
  });

  test('a task that was removed from its day does not use it', () async {
    await insertRows(database, {
      'routines': routineRow,
      'tasks': {..._fixedDay, 'removed': 1},
    });

    expect(await isUsed(), isFalse);
  });

  for (final table in ['tasks', 'routine_versions']) {
    test('a read of $table that the database refuses is a write '
        'failure', () async {
      await database.customStatement('ALTER TABLE $table RENAME TO lost');

      await expectLater(isUsed(), throwsA(isWriteFailure(isDiskFull: false)));
    });
  }
}
