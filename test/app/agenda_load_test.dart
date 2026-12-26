import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../support/database/fill_board.dart';
import '../support/database/recorded_reads.dart';
import '../support/database/screen_connection.dart';
import '../support/input/press_character.dart';
import '../support/motion/watch_agenda_items.dart';
import '../support/oracle/measured_moment.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_shell.dart';
import '../support/tasks/sample_task.dart';

const int _daysInYear = 365;
const int _crowd = 40;

final Day _nextMonday = Day(2026, 12, 28);

/// 5000 tasks from [_firstDay], a year of them, as many on each day.
final List<Task> _year = [
  for (var index = 0; index < 5000; index++)
    sampleTask(id: 'year$index').copyWith(
      day: _firstDay.addDays(index % _daysInYear),
      dueDay: _firstDay.addDays(index % _daysInYear),
      status: TaskStatus.done,
    ),
];

// Half a year before today, for the week after it to have tasks too.
final Day _firstDay = Day(2026, 7, 1);

/// 40 more blocks today, from 06:00 to 22:00.
final List<Task> _today40 = [
  for (var index = 0; index < _crowd; index++)
    sampleTask(id: 'crowd$index').copyWith(
      startTime: () => ClockTime(6 + index % 16, 0),
      endTime: ClockTime(7 + index % 16, 0),
    ),
];

/// Shows the agenda over 5000 tasks and 40 more today, in a window where the
/// hours do not fit, and gives what is read from then on.
Future<RecordedReads> _pumpFull(WidgetTester tester) async {
  final reads = RecordedReads();
  final database = AppDatabase(screenConnection(interceptor: reads));
  await tester.runAsync(
    () => fillBoard(
      database,
      tasks: [..._year, ..._today40],
      now: () => measuredMoment,
    ),
  );
  await pumpShell(
    tester,
    database: database,
    physicalSize: const Size(1920, 640),
    overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
  );
  await waitForDatabase(tester);
  await tester.pump(const Duration(seconds: 1));
  expect(agendaBlock('crowd0'), findsOneWidget);
  reads.all.clear();
  return reads;
}

void main() {
  testWidgets('with 40 blocks in a day and 5000 tasks in a year, scrolling '
      'builds no block again and reads nothing', (tester) async {
    final reads = await _pumpFull(tester);
    final built = watchAgendaItems();
    final scroll = agendaScroll(tester);
    final before = scroll.pixels;
    final wheel = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(agendaSight(tester).center);

    await tester.sendEventToBinding(wheel.scroll(const Offset(0, 300)));
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pump();

    expect(scroll.pixels, greaterThan(before));
    expect(built, isEmpty);
    expect(reads.all, isEmpty);
  }, variant: onWindows);

  testWidgets('with 40 blocks in a day and 5000 tasks in a year, the week '
      'after reads its own tasks, and nothing else', (tester) async {
    final reads = await _pumpFull(tester);
    final onNextWeek = _year
        .where((task) => task.day.weekStart == _nextMonday)
        .length;
    final built = watchAgendaItems();

    await pressCharacter(tester, '}');
    await waitForDatabase(tester);

    expect(agendaDay(_nextMonday), findsOneWidget);
    expect(reads.countsOf('tasks'), [onNextWeek]);
    expect(built.where((id) => id.startsWith('crowd')), isEmpty);
  }, variant: onWindows);
}
