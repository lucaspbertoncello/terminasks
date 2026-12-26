import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../support/database/fill_board.dart';
import '../support/database/recorded_reads.dart';
import '../support/database/screen_connection.dart';
import '../support/input/click_on.dart';
import '../support/input/press_character.dart';
import '../support/oracle/measured_moment.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_shell.dart';
import '../support/pump/pump_week.dart';
import '../support/tasks/sample_task.dart';

const int _daysInYear = 365;

final _tasks = [
  for (var index = 0; index < 5000; index++)
    sampleTask(id: 'task$index').copyWith(
      day: Day(2026, 1, 1).addDays(index % _daysInYear),
      dueDay: Day(2026, 1, 1).addDays(index % _daysInYear),
      position: index.toDouble(),
    ),
];

int _countOfWeek(Day day) {
  return _tasks.where((it) => it.day.weekStart == day.weekStart).length;
}

void main() {
  testWidgets('with 5000 tasks in a year, opening the form, moving a task and '
      'changing day read at most a week of them', (tester) async {
    final reads = RecordedReads();
    final database = AppDatabase(screenConnection(interceptor: reads));
    await tester.runAsync(
      () => fillBoard(database, tasks: _tasks, now: () => measuredMoment),
    );
    await pumpShell(tester, database: database);
    await waitForDatabase(tester);
    await tester.pump(const Duration(seconds: 1));
    final container = tester.container();
    final today = _tasks.where((it) => it.day == measuredDay).toList();
    final ofWeek = _countOfWeek(measuredDay);
    expect(ofWeek, inInclusiveRange(90, 100));

    // How many tasks each read of [act] gave.
    Future<List<int>> readBy(Future<void> Function() act) async {
      reads.all.clear();
      await act();
      await waitForDatabase(tester);
      await settleLayer(tester);
      return [
        for (final (:statement, :rows) in reads.all)
          if (statement.contains('"tasks"')) rows.length,
      ];
    }

    expect(await readBy(() => pressCharacter(tester, 'n')), isEmpty);
    expect(formBox, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);
    expect(await readBy(() => openTask(tester, today.first.id)), isEmpty);
    expect(formBox, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    final moved = today.first.id;
    final byMoving = await readBy(
      () => clickOn(tester, cardPart(moved, 'move')),
    );
    final board = container.read(boardProvider).value!;
    expect(
      board.columns
          .singleWhere((it) => it.status == TaskStatus.doing)
          .tasks
          .map((it) => it.id),
      [moved],
    );
    expect(byMoving, isNotEmpty);
    expect(byMoving, everyElement(lessThanOrEqualTo(ofWeek)));

    expect(await readBy(() => pressCharacter(tester, ']')), isEmpty);
    expect(container.read(openDayProvider), measuredDay.addDays(1));

    final byWeek = await readBy(() => pressCharacter(tester, '{'));
    final before = container.read(openDayProvider);
    expect(before.weekStart, measuredDay.weekStart.addDays(-7));
    expect(byWeek, [_countOfWeek(before)]);
  }, variant: onWindows);
}
