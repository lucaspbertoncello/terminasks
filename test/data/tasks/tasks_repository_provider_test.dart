import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';

import '../../support/database/sample_rows.dart';
import '../../support/tasks/sample_task.dart';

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

    await container.read(tasksRepositoryProvider).add(sampleTask());

    final rows = await rowsOf(database, 'tasks');
    expect(rows.single['id'], 't1');
    expect(rows.single['updated_at'], savedAt);
  });
}
