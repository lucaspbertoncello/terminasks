import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/domain/routines/change/routine_change.dart';

import '../../support/database/sample_rows.dart';

void main() {
  test('saves in the database of the app, at the time of the app', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        readNowProvider.overrideWithValue(() => savedMoment),
      ],
    );

    await container
        .read(routinesRepositoryProvider)
        .apply(RoutineChange(routineId: 'routine-1', parts: const []));

    expect(await rowsOf(database, 'routines'), [routineRow]);
  });
}
