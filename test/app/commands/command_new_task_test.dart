import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../support/cursor/framed_card.dart';
import '../../support/input/focus_task.dart';
import '../../support/input/has_focus.dart';
import '../../support/input/is_with_frame.dart';
import '../../support/motion/last_minute.dart';
import '../../support/motion/trip_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_board.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_command_line.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/tasks/tasks_in_a_row.dart';

const String _title = 'Ligar para o contador';

Future<void> _go(WidgetTester tester, AppLifecycleState state) async {
  tester.binding.handleAppLifecycleStateChanged(state);
  await settleLayer(tester);
}

/// Shows the app with 30 tasks to do, where the new one is called `new`.
Future<ProviderContainer> _pumpLongColumn(
  WidgetTester tester, {
  BoardFilter filter = BoardFilter.empty,
}) {
  return pumpDay(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 30),
    filter: filter,
    overrides: [newIdProvider.overrideWithValue(() => 'new')],
  );
}

void main() {
  testWidgets('with a card selected in a full column, the new one gets the '
      'focus and is seen whole, also after another window', (tester) async {
    // In a test, the focus only follows the window after it is asked to.
    FocusManager.instance.listenToApplicationLifecycleChangesIfSupported();
    final container = await pumpBoard(tester, 'boardFull');
    container.read(selectedTaskProvider.notifier).select('budget');
    await focusTask(tester, 'budget');

    await runCommand(tester, 'nova $_title');

    final task = container.read(selectedCardProvider);
    expect(task?.title, _title);
    final id = container.selected!;
    expect(hasFocus(tester, cardPart(id)), isTrue);
    expect(await isFramed(tester, id), isTrue);

    await _go(tester, AppLifecycleState.inactive);
    await _go(tester, AppLifecycleState.resumed);
    expect(container.selected, id);
    expect(hasFocus(tester, cardPart(id)), isTrue);
  }, variant: onWindows);

  testWidgets('the column goes from its start to the new card, which is due '
      'after the others', (tester) async {
    final container = await _pumpLongColumn(tester);
    container.read(selectedTaskProvider.notifier).select('task0');
    await focusTask(tester, 'task0');
    final column = Scrollable.of(tester.element(cardPart('task0'))).position;
    expect(column.pixels, 0);

    await runCommand(tester, 'nova $_title');

    expect(container.selected, 'new');
    expect(column.pixels, closeTo(column.maxScrollExtent, 5));
    expect(await isFramed(tester, 'new'), isTrue);
  }, variant: onWindows);

  testWidgets('a filter that hides the new task leaves no card selected, with '
      'the notice alone', (tester) async {
    final container = await _pumpLongColumn(
      tester,
      filter: BoardFilter.empty.toggled(FilterFacet.priority, '4'),
    );

    await runCommand(tester, 'nova $_title');

    expect(find.text('criada, mas fora do filtro de agora'), findsOne);
    expect(find.text('criada: $_title'), findsNothing);
    expect(container.selected, isNull);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('with a day that is gone open, it goes to the late ones of today '
      'and no card is selected', (tester) async {
    final container = await _pumpLongColumn(tester);
    container.open(Day(2026, 12, 23));
    await settleLayer(tester);

    await runCommand(tester, 'nova $_title');

    expect(find.text('criada: $_title'), findsOne);
    expect(container.toasts, ['tarefa marcada para qui, 24 de dezembro']);
    expect(container.selected, isNull);
    container.open(today);
    await settleLayer(tester);
    expect(cardTitles(tester, status: TaskStatus.late), [_title]);
    await letNoticesLeave(tester);
  }, variant: onWindows);
}
