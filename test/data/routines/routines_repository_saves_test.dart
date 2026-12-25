import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/routines/routines_repository.dart';

import '../../support/database/oracle_store_rows.dart';
import '../../support/database/sample_rows.dart';
import '../../support/oracle/oracle_saves.dart';

void main() {
  late AppDatabase database;
  late RoutinesRepository routines;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    routines = RoutinesRepository(database, now: () => savedMoment);
    await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
  });
  tearDown(() => database.close());

  for (final action in [
    OracleSaveAction.create,
    OracleSaveAction.all,
    OracleSaveAction.stop,
    OracleSaveAction.repeat,
  ]) {
    group(action.name, () {
      for (final save in oracleSaves(action)) {
        test(save.name, () async {
          await saveOracleStore(database, save.before);
          expect(await readParts(database), save.before.parts);
          expect(
            await oracleTasksOf(database),
            unorderedEquals(save.before.tasks),
          );
          final decided = decideOracleSave(save);
          if (decided == null) {
            fail('Nothing was decided');
          }

          await routines.apply(decided.change);

          expect(await readParts(database), save.after.parts);
          expect(
            await oracleTasksOf(database),
            unorderedEquals(save.after.tasks),
          );
        });
      }
    });
  }
}
