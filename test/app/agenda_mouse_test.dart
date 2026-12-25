import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/fakes/watched_tasks_repository.dart';
import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

final Day _tuesday = Day(2026, 12, 22);
final Day _lastThursday = Day(2026, 12, 17);

/// The room of the ring, above and below an item.
const double _ring = 2;

Future<void> _closeForm(WidgetTester tester) async {
  layersOf(tester).close();
  await settleLayer(tester);
}

void _expectWholeInSight(WidgetTester tester, Finder item) {
  final sight = agendaSight(tester);
  final rect = tester.getRect(item);
  expect(rect.top, greaterThanOrEqualTo(sight.top + _ring));
  expect(rect.bottom, lessThanOrEqualTo(sight.bottom - _ring));
}

void main() {
  testWidgets('a day of the header opens it, and the week stays', (
    tester,
  ) async {
    final container = await pumpAgendaDay(tester, tasks: [sampleTask()]);

    await clickOn(tester, agendaDay(_tuesday));
    await tester.pump();

    expect(container.read(openDayProvider), _tuesday);
    expect(agendaBlock('t1'), findsOneWidget);
    // The open day is the wide one.
    expect(
      tester.getSize(agendaDay(_tuesday)).width,
      greaterThan(tester.getSize(agendaDay(sampleTask().day)).width),
    );
  }, variant: onWindows);

  for (final (name, item) in [
    ('a block', agendaBlock('t1')),
    ('a chip', agendaChip('any')),
    ('a plate', agendaBlock('past')),
  ]) {
    testWidgets('a click on $name selects the task and opens its form, which '
        'gives the focus back', (tester) async {
      final container = await pumpAgendaDay(
        tester,
        tasks: [
          sampleTask(),
          anyTimeTask('any'),
          timedTask(
            'past',
            start: 9,
            end: 10,
            day: _tuesday,
          ).copyWith(status: TaskStatus.done),
        ],
      );

      await clickOn(tester, item);
      await settleLayer(tester);
      expect(formBox, findsOneWidget);
      expect(container.read(selectedTaskProvider), anyOf('t1', 'any', 'past'));

      await _closeForm(tester);
      expect(formBox, findsNothing);
      expect(hasFocus(tester, item), isTrue);
    }, variant: onWindows);
  }

  testWidgets('a block half behind the header ends whole in sight', (
    tester,
  ) async {
    await pumpAgendaDay(
      tester,
      tasks: [timedTask('noon', start: 12, end: 14)],
      physicalSize: const Size(980, 640),
    );
    final block = agendaBlock('noon');
    final sight = agendaSight(tester);
    final half = tester.getRect(block).top + 40 - sight.top;
    await turnWheel(tester, sight.center, Offset(0, half));
    expect(tester.getRect(block).top, sight.top - 40);

    await tester.tapAt(Offset(tester.getCenter(block).dx, sight.top + 20));
    await settleLayer(tester);

    expect(formBox, findsOneWidget);
    _expectWholeInSight(tester, block);
  }, variant: onWindows);

  testWidgets('the chip of a late task takes to the plate that it left in the '
      'hours', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [
        ...twoStrips(),
        lateTask('owed', from: _tuesday),
      ],
      physicalSize: const Size(980, 640),
    );
    expect(tester.getRect(agendaBlock('owed')).top, greaterThan(500));
    await turnWheel(tester, agendaSight(tester).center, const Offset(0, 80));

    await clickOn(tester, agendaChip('owed', 'title'));
    await settleLayer(tester);
    _expectWholeInSight(tester, agendaBlock('owed'));

    await _closeForm(tester);
    expect(hasFocus(tester, agendaBlock('owed')), isTrue);
  }, variant: onWindows);

  testWidgets('a click on an empty hour does nothing', (tester) async {
    final container = await pumpAgendaDay(tester, tasks: [sampleTask()]);

    await tester.tapAt(agendaSight(tester).bottomCenter - const Offset(0, 9));
    await tester.pump();

    expect(container.read(selectedTaskProvider), isNull);
    expect(container.read(openLayerProvider), isNull);
    expect(container.read(openDayProvider), sampleTask().day);
  }, variant: onWindows);

  testWidgets('the box completes and reopens, and the selection stays', (
    tester,
  ) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [sampleTask()],
      overrides: [watchedTasksRepository()],
    );
    container.read(selectedTaskProvider.notifier).select('other');

    for (final label in ['Reabrir', 'Concluir']) {
      await clickOn(tester, agendaBlock('t1', 'box'));
      await waitForDatabase(tester);

      expect(find.bySemanticsLabel('$label: Regar as plantas'), findsOneWidget);
    }
    expect(container.read(selectedTaskProvider), 'other');
    expect(formBox, findsNothing);
  }, variant: onWindows);

  testWidgets('the plate of a task that lives in today opens its form, which '
      'saves, and the focus goes back to the plate', (tester) async {
    await pumpAgendaDay(
      tester,
      tasks: [lateTask('parcel', from: _lastThursday)],
      openDay: _lastThursday,
    );
    final plate = agendaBlock('parcel');

    await clickOn(tester, plate);
    await settleLayer(tester);
    await writeText(tester, 'Buscar a encomenda');
    await clickOn(tester, find.byKey(const ValueKey('submit')));
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('^Buscar a encomenda')),
      findsOneWidget,
    );
    expect(hasFocus(tester, plate), isTrue);
  }, variant: onWindows);
}
