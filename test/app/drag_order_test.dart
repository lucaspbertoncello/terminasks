import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../support/database/screen_connection.dart';
import '../support/database/startup_file.dart';
import '../support/drag/card_in_hand.dart';
import '../support/oracle/measured_moment.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_shell.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// Shows the app on the data of [file], and waits for its cards.
Future<AppDatabase> _open(WidgetTester tester, StartupFile file) async {
  final database = AppDatabase(
    screenConnection(file: file.file),
    now: () => measuredMoment,
  );
  await pumpShell(tester, database: database);
  await waitForDatabase(tester);
  return database;
}

void main() {
  testWidgets('a card dropped between two others is there also after the app '
      'is opened again', (tester) async {
    const order = ['task0', 'task3', 'task1', 'task2'];
    final file = StartupFile();
    await tester.runAsync(
      () => file.addTasks(tasksInARow(TaskStatus.doing, 4)),
    );
    final database = await _open(tester, file);
    final hand = await CardInHand.take(tester, 'task3');
    await hand.bringOver(TaskStatus.doing, 'task1', above: 5);
    await hand.drop();
    await settleDrop(tester);
    expect(cardsIn(tester, TaskStatus.doing), order);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(database.close);
    await _open(tester, file);

    expect(cardsIn(tester, TaskStatus.doing), order);
  });
}
