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

void main() {
  late AppDatabase database;
  late DateTime now;
  late RoutinesRepository routines;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    now = savedMoment;
    routines = RoutinesRepository(database, now: () => now);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
  });
  tearDown(() => database.close());

  Future<void> save(String routineId, List<RoutinePart> parts) {
    return routines.apply(RoutineChange(routineId: routineId, parts: parts));
  }

  final first = samplePart(untilDay: Day(2026, 12, 19));
  final second = samplePart(id: 'p2', sinceDay: Day(2026, 12, 20));
  final other = samplePart(
    id: 'p3',
    routineId: 'r2',
    sinceDay: Day(2026, 12, 10),
  );

  test('gives the parts of one routine, by the day each one starts', () async {
    await save('r1', [second, first]);
    await save('r2', [other]);

    expect(await routines.partsOf('r1'), [first, second]);
    expect(await routines.partsOf('r2'), [other]);
    expect(await routines.partsOf('r3'), isEmpty);
  });

  group('watching', () {
    test('gives the parts of every routine, from the oldest one', () async {
      // r2 was born before r1, but starts later and was saved after it.
      now = savedMoment.add(const Duration(minutes: 4));
      await save('r1', [second, first]);
      now = savedMoment;
      await save('r2', [other]);

      expect(await routines.watchParts().first, [other, first, second]);
    });

    test('keeps together the parts of routines born at once', () async {
      await save('r2', [other]);
      await save('r1', [first, second]);

      expect(await routines.watchParts().first, [first, second, other]);
    });

    test('tells once of each change, with all of it', () async {
      final seen = <List<RoutinePart>>[];
      final subscription = routines.watchParts().listen(seen.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      expect(seen, [isEmpty]);

      await save('r1', [first, second]);
      await pumpEventQueue();
      expect(seen.skip(1), [
        [first, second],
      ]);

      final fewerDays = samplePart(
        untilDay: first.untilDay,
        weekdays: Weekdays.workdays,
      );
      await save('r1', [fewerDays]);
      await pumpEventQueue();
      expect(seen.skip(2), [
        [fewerDays],
      ]);
    });

    test('tells when only the weekdays change', () async {
      await save('r1', [first]);
      final seen = <List<RoutinePart>>[];
      final subscription = routines.watchParts().listen(seen.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      // The table of the weekdays alone, with no other row touched.
      final weekdays = database.delete(database.routineVersionWeekdaysTable)
        ..where((row) => row.weekday.equals(DateTime.sunday));
      await weekdays.go();
      await pumpEventQueue();

      expect(seen, hasLength(2));
      expect(seen.last.single.content.weekdays, Weekdays([1, 2, 3, 4, 5, 6]));
    });
  });
}
