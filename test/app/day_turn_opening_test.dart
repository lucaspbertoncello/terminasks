import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/shell/app_shell.dart';

import '../support/clock/moved_clock.dart';
import '../support/database/fill_board.dart';
import '../support/database/screen_connection.dart';
import '../support/drag/card_in_hand.dart';
import '../support/motion/day_scene.dart';
import '../support/motion/flying_cards.dart';
import '../support/motion/last_minute.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_shell.dart';

void main() {
  testWidgets('an app that opens as midnight strikes turns the day at once, '
      'and not a minute later', (tester) async {
    final clock = MovedClock(lastMinute);
    final database = AppDatabase(screenConnection(), now: clock.read);
    await tester.runAsync(
      () => fillBoard(database, tasks: lastTasks, now: clock.read),
    );

    await pumpShell(
      tester,
      readNow: clock.read,
      database: database,
      // Today is known by now, and the screen is yet to be shown.
      home: Builder(
        builder: (_) {
          clock.time = midnight;
          return const AppShell();
        },
      ),
    );
    await waitForDatabase(tester);
    await settleTurn(tester);

    final container = tester.container();
    expect(container.read(todayProvider), friday);
    expect(container.openCode, friday.code);
    expect(container.isTurning, isFalse);
    expect(container.toasts, [turnText]);
    expect(cardsIn(tester, TaskStatus.late), hasLength(2));
    expectAllLanded(tester, container);
    expectAllAtRest(tester, ['old0', 'old1', 'new0']);
    await letNoticesLeave(tester);
  });
}
