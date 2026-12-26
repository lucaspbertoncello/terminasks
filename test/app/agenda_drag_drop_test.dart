import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/ringed_item.dart';
import '../support/drag/block_in_hand.dart';
import '../support/fakes/watched_tasks_repository.dart';
import '../support/input/has_focus.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_until_done.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

final Day _friday = Day(2026, 12, 25);
final Day _tuesday = Day(2026, 12, 22);

/// What was given to be saved since the app opened.
List<Task> _savedIn(ProviderContainer container) {
  final tasks = container.read(tasksRepositoryProvider);
  return (tasks as WatchedTasksRepository).saved;
}

void main() {
  testWidgets('it is saved where it was dropped, selected and with the focus, '
      'and shares the day with the ones that it crosses', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('noon', start: 12, end: 14),
        timedTask('party', start: 16, end: 18, day: _friday),
      ],
      physicalSize: const Size(1280, 720),
    );
    await turnWheel(tester, agendaSight(tester).center, const Offset(0, -130));
    final pixels = agendaScroll(tester).pixels;
    final party = tester.getRect(agendaBlock('party'));
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_friday, down: 12 * quarterHeight);
    expect(agendaTargetOf(tester), '2026-12-25 15:00-17:00');
    expect(tester.getRect(agendaBlock('party')), party);

    await hand.drop();

    expect(agendaDragOf(tester), isNull);
    final saved = await pumpUntilDone(
      tester,
      () => container.read(tasksRepositoryProvider).find('noon'),
    );
    expect(saved?.day, _friday);
    expect(saved?.startTime, ClockTime(15, 0));
    expect(saved?.endTime, ClockTime(17, 0));
    final shared = tester.getRect(agendaBlock('noon'));
    expect(shared.width, lessThan(party.width / 2));
    expect(
      tester.getRect(agendaBlock('party')).width,
      closeTo(shared.width, 1),
    );
    expect(shared.overlaps(tester.getRect(agendaBlock('party'))), isFalse);
    expect(container.read(selectedTaskProvider), 'noon');
    expect(hasFocus(tester, agendaBlock('noon')), isTrue);
    expect(await isRinged(tester, agendaBlock('noon')), isTrue);
    expect(agendaScroll(tester).pixels, pixels);
  }, variant: onWindows);

  for (final (name, task) in [
    ('an ordinary one', timedTask('noon', start: 12, end: 14)),
    (
      'one that ends with the day',
      timedTask('noon', start: 12, end: 14).copyWith(
        startTime: () => ClockTime(23, 45),
        endTime: ClockTime(23, 59),
      ),
    ),
    (
      'one with only a deadline',
      timedTask('noon', start: 12, end: 14).copyWith(startTime: () => null),
    ),
  ]) {
    testWidgets('dropped where it was, $name is not saved', (tester) async {
      final container = await pumpAgendaDay(
        tester,
        tasks: [task],
        overrides: [watchedTasksRepository()],
      );
      await turnWheel(tester, agendaSight(tester).center, const Offset(0, 500));
      final hand = await BlockInHand.take(
        tester,
        'noon',
        press: tester.getCenter(agendaBlock('noon')),
      );
      expect(agendaDragOf(tester), isNotNull);

      await hand.drop();

      expect(agendaDragOf(tester), isNull);
      expect(_savedIn(container), isEmpty);
      expect(container.read(selectedTaskProvider), 'noon');
      // And one step away from there, it is.
      final away = await BlockInHand.take(
        tester,
        'noon',
        press: tester.getCenter(agendaBlock('noon')),
      );
      await away.bringBy(const Offset(6, -quarterHeight));
      await away.drop();
      expect(_savedIn(container), hasLength(1));
    }, variant: onWindows);
  }

  testWidgets('dropped on a day that is gone, it goes to the late ones of '
      'today, with the focus on the plate that it leaves', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
    );
    final hand = await BlockInHand.take(tester, 'noon');
    await hand.bringToDay(_tuesday);

    await hand.drop();
    await tester.pump();

    expect(agendaDragOf(tester), isNull);
    expect(agendaChip('noon'), findsOneWidget);
    expect(
      find.text('esse dia já passou: a tarefa foi para o atraso de hoje'),
      findsOneWidget,
    );
    expect(container.read(selectedTaskProvider), 'noon');
    expect(hasFocus(tester, agendaBlock('noon')), isTrue);
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 1));
  }, variant: onWindows);

  testWidgets(
    'with the notes open over it, and in a window that gets narrower, '
    'the block is still under the mouse',
    (tester) async {
      await pumpAgendaDay(
        tester,
        tasks: [timedTask('noon', start: 12, end: 14)],
      );
      await openNotes(tester);
      final hand = await BlockInHand.take(tester, 'noon');

      for (final width in [1920.0, 1300.0]) {
        tester.view.physicalSize = Size(width, 1080);
        await tester.pump();
        for (final day in [_friday, _tuesday, sampleTask().day]) {
          await hand.bringToDay(day, down: quarterHeight);
          final column = tester.getRect(agendaDay(day));
          final block = tester.getRect(agendaBlock('noon'));
          expect(agendaTargetOf(tester), '${day.code} 12:15-14:15');
          expect(block.left, greaterThanOrEqualTo(column.left));
          expect(block.right, lessThanOrEqualTo(column.right));
        }
      }
      await hand.loseMouse();
      await settleLayer(tester);
    },
    variant: onWindows,
  );
}
