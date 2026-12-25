import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';

import '../pump/pump_day.dart';
import '../pump/pump_until_done.dart';

/// Changes the tasks in the database by [change] and shows the board as it is
/// in the first instant after it: the clock of the test stands still.
Future<void> changeBoard(
  WidgetTester tester,
  ProviderContainer container,
  Future<void> Function(TasksRepository tasks) change,
) async {
  await pumpUntilDone(
    tester,
    () => change(container.read(tasksRepositoryProvider)),
  );
  await waitForDatabase(tester);
}
