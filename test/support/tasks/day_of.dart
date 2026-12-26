import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../pump/pump_until_done.dart';

/// The day on which the task [id] is in the database, or null when it is not
/// there.
Future<Day?> dayOf(
  WidgetTester tester,
  ProviderContainer container,
  String id,
) async {
  final task = await pumpUntilDone(
    tester,
    () => container.read(tasksRepositoryProvider).find(id),
  );
  return task?.day;
}
