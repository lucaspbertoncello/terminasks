import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../support/database/refused_writes.dart';
import '../support/drag/block_in_hand.dart';
import '../support/fakes/held_tasks_repository.dart';
import '../support/fakes/slow_tasks_repository.dart';
import '../support/input/has_focus.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_until_done.dart';
import '../support/tasks/agenda_tasks.dart';

final Day _friday = Day(2026, 12, 25);
final Day _nextWeek = Day(2026, 12, 31);

const Duration _frame = Duration(milliseconds: 16);

Future<Day?> _savedDay(WidgetTester tester, ProviderContainer container) async {
  final task = await pumpUntilDone(
    tester,
    () => container.read(tasksRepositoryProvider).find('noon'),
  );
  return task?.day;
}

void main() {
  testWidgets(
    'until the database answers the block is where it was dropped, in '
    'every frame, whatever is done',
    (tester) async {
      final container = await pumpAgendaDay(
        tester,
        tasks: [timedTask('noon', start: 12, end: 14)],
        overrides: [heldTasksRepository],
      );
      final repository =
          container.read(tasksRepositoryProvider) as HeldTasksRepository;
      final hand = await BlockInHand.take(tester, 'noon');
      await hand.bringToDay(_friday, down: 4 * quarterHeight);
      final dropped = tester.getRect(agendaBlock('noon'));
      await hand.release();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      hideWindow(tester);
      showWindow(tester);
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(_frame);
        expect(tester.getRect(agendaBlock('noon')), dropped);
      }
      expect(agendaDragOf(tester), isNotNull);

      repository.answer();
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(Duration.zero);
        expect(tester.getRect(agendaBlock('noon')), dropped);
      }
      expect(agendaDragOf(tester), isNull);
      expect(await _savedDay(tester, container), _friday);
    },
    variant: onWindows,
  );

  testWidgets('also when the list takes long to arrive after it was saved', (
    tester,
  ) async {
    final delay = ReadingDelay();
    await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
      overrides: [slowTasksRepository(delay)],
    );
    delay.time = const Duration(milliseconds: 300);
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_friday);
    final dropped = tester.getRect(agendaBlock('noon'));

    await hand.drop();
    expect(agendaDragOf(tester), isNotNull);
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(_frame);
      expect(tester.getRect(agendaBlock('noon')), dropped);
    }

    expect(agendaDragOf(tester), isNull);
  }, variant: onWindows);

  testWidgets('until another week arrives, a block of the old one, still on '
      'screen, is not dragged', (tester) async {
    final delay = ReadingDelay();
    final container = await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
      overrides: [slowTasksRepository(delay)],
    );
    delay.time = const Duration(milliseconds: 300);
    container.read(openDayProvider.notifier).open(_nextWeek);
    await tester.pump();

    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_friday);
    expect(agendaDragOf(tester), isNull);
    await hand.drop();

    expect(await _savedDay(tester, container), Day(2026, 12, 24));
    await tester.pump(delay.time);
    await waitForDatabase(tester);
    expect(agendaDay(_nextWeek), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a write that is refused takes it back at once, selected and '
      'with the focus, and says why', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
    );
    final database = container.read(appDatabaseProvider);
    await tester.runAsync(() => refuseChanges(database, 'noon'));
    final before = tester.getRect(agendaBlock('noon'));
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_friday);
    expect(tester.getRect(agendaBlock('noon')), isNot(before));

    await hand.drop();

    expect(agendaDragOf(tester), isNull);
    expect(tester.getRect(agendaBlock('noon')), before);
    expect(
      container.read(statusMessageProvider)?.text,
      'o banco recusou a gravação; a mudança foi desfeita',
    );
    expect(container.read(selectedTaskProvider), 'noon');
    expect(hasFocus(tester, agendaBlock('noon')), isTrue);
    await tester.pump(const Duration(seconds: 7));
  }, variant: onWindows);

  testWidgets('a second drag right after the first one goes on from where that '
      'one left the block', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
    );
    final first = await BlockInHand.take(tester, 'noon');
    await first.bringToDay(_friday);
    await first.drop();
    final second = await BlockInHand.take(tester, 'noon');
    expect(agendaTargetOf(tester), '2026-12-25 12:00-14:00');
    await second.bringBy(const Offset(0, 4 * quarterHeight));
    await second.drop();

    expect(agendaDragOf(tester), isNull);
    final saved = await pumpUntilDone(
      tester,
      () => container.read(tasksRepositoryProvider).find('noon'),
    );
    expect(saved?.day, _friday);
    expect(saved?.startTime, ClockTime(13, 0));
  }, variant: onWindows);

  testWidgets('another week that opens while the database does not answer ends '
      'the drag, and what was dropped is still saved', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
      overrides: [heldTasksRepository],
    );
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_friday);
    await hand.release();
    await tester.pump();
    expect(agendaDragOf(tester), isNotNull);

    await openInAgenda(tester, _nextWeek);
    expect(agendaDragOf(tester), isNull);
    expect(agendaDay(_nextWeek), findsOneWidget);
    expect(agendaBlock('noon'), findsNothing);

    (container.read(tasksRepositoryProvider) as HeldTasksRepository).answer();
    await waitForDatabase(tester);
    expect(await _savedDay(tester, container), _friday);
  }, variant: onWindows);
}
