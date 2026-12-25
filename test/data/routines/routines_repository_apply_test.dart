import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/routines_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../support/database/sample_rows.dart';
import '../../support/routines/sample_part.dart';

const String _later = '2026-12-24T17:40:00.000Z';
final DateTime _laterMoment = DateTime.utc(2026, 12, 24, 17, 40);

void main() {
  late AppDatabase database;
  late DateTime now;
  late RoutinesRepository routines;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    now = savedMoment;
    routines = RoutinesRepository(database, now: () => now);
    await insertRows(database, {
      'categories': {...categoryRow, 'id': 'c1'},
      'note_folders': noteFolderRow,
      'notes': noteRow,
    });
  });
  tearDown(() => database.close());

  Future<void> save(List<RoutinePart> parts) {
    return routines.apply(RoutineChange(routineId: 'r1', parts: parts));
  }

  Future<SampleRow> rowOf(String table, String id) async {
    final rows = await rowsOf(database, table);
    return rows.singleWhere((row) => row['id'] == id);
  }

  test('saves a new routine, its part and its weekdays', () async {
    await save([
      samplePart(untilDay: Day(2026, 12, 31), weekdays: Weekdays([1, 3])),
    ]);

    expect(await rowsOf(database, 'routines'), [
      {'id': 'r1', 'created_at': savedAt, 'updated_at': savedAt},
    ]);
    expect(await rowsOf(database, 'routine_versions'), [
      {
        'id': 'p1',
        'routine_id': 'r1',
        'since_day': '2026-12-01',
        'until_day': '2026-12-31',
        'title': 'Regar as plantas',
        'description': 'As da varanda.',
        'category_id': 'c1',
        'priority': 3,
        'note_id': null,
        'no_time': 0,
        'start_time': '09:00',
        'end_time': '10:00',
        'created_at': savedAt,
        'updated_at': savedAt,
      },
    ]);
    expect(
      await rowsOf(database, 'routine_version_weekdays'),
      unorderedEquals([
        {'routine_version_id': 'p1', 'weekday': 1},
        {'routine_version_id': 'p1', 'weekday': 3},
      ]),
    );
  });

  test('a part that changes in place keeps its row, and only its new '
      'weekdays', () async {
    final part = samplePart(weekdays: Weekdays([1, 3]));
    await save([part]);
    final before = await rowOf('routine_versions', 'p1');
    now = _laterMoment;

    await save([
      samplePart(untilDay: Day(2026, 12, 31), weekdays: Weekdays([3, 5])),
    ]);

    expect(await rowsOf(database, 'routine_versions'), [
      {...before, 'until_day': '2026-12-31', 'updated_at': _later},
    ]);
    expect(
      await rowsOf(database, 'routine_version_weekdays'),
      unorderedEquals([
        {'routine_version_id': 'p1', 'weekday': 3},
        {'routine_version_id': 'p1', 'weekday': 5},
      ]),
    );
  });

  test('a part that changes in place keeps its note', () async {
    await save([samplePart()]);
    await database.customStatement(
      "UPDATE routine_versions SET note_id = 'note-1'",
    );

    await save([samplePart(weekdays: Weekdays.workdays)]);

    expect((await rowOf('routine_versions', 'p1'))['note_id'], 'note-1');
  });

  test('leaves alone the part that did not change', () async {
    final over = samplePart(untilDay: Day(2026, 12, 19));
    await save([over, samplePart(id: 'p2', sinceDay: Day(2026, 12, 20))]);
    final before = await rowOf('routine_versions', 'p1');
    now = _laterMoment;

    await save([
      over,
      samplePart(
        id: 'p2',
        sinceDay: Day(2026, 12, 20),
        untilDay: Day(2026, 12, 23),
      ),
    ]);

    expect(await rowOf('routine_versions', 'p1'), before);
    expect((await rowOf('routine_versions', 'p2'))['updated_at'], _later);
  });

  test('a routine keeps when it was born, and tells its last change', () async {
    await save([samplePart()]);
    now = _laterMoment;

    await save([samplePart()]);

    expect(await rowsOf(database, 'routines'), [
      {'id': 'r1', 'created_at': savedAt, 'updated_at': _later},
    ]);
  });
}
