import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/heatmap/heatmap_keys.dart';
import '../support/input/click_on.dart';
import '../support/input/focus_task.dart';
import '../support/input/is_with_frame.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/pump/pump_heatmap_detail.dart';
import '../support/pump/pump_heatmap_tools.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_until_done.dart';
import '../support/tasks/sample_task.dart';

void main() {
  testWidgets('V lets the selected task and its focus go', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await focusTask(tester, 't1');
    expect(container.read(selectedTaskProvider), 't1');

    await pressInApp(tester, writes('V'));

    expect(container.read(viewProvider), AppView.heatmap);
    expect(heatmapBox, findsOneWidget);
    expect(container.read(selectedTaskProvider), isNull);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('the question of a deletion leaves with the board, and s deletes '
      'nothing', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await focusTask(tester, 't1');
    await pressInApp(tester, writes('d'));
    expect(container.read(openLayerProvider), isNotNull);

    container.read(viewActionsProvider).show(AppView.heatmap);
    await settleLayer(tester);
    expect(container.read(openLayerProvider), isNull);
    await pressInApp(tester, writes('s'));

    final task = await pumpUntilDone(
      tester,
      () => container.read(tasksRepositoryProvider).find('t1'),
    );
    expect(task, isNotNull);
  }, variant: onWindows);

  testWidgets('the list of a filter of the board is not open on the heatmap, '
      'nor the one of the heatmap on the board', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await pressInApp(tester, writes('f'));
    expect(filterList, findsOneWidget);

    await pressInApp(tester, writes('V'));
    expect(container.read(viewProvider), AppView.heatmap);
    expect(filterList, findsNothing);

    await clickInHeatmap(tester, toolsPart('categories'));
    await settleLayer(tester);
    expect(container.read(openFacetProvider), isNotNull);
    expect(filterList, findsOneWidget);
    container.read(viewActionsProvider).show(AppView.board);
    await settleLayer(tester);

    expect(container.read(openFacetProvider), isNull);
    expect(filterList, findsNothing);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('abrir no quadro leads to the board, on the day of the '
      'map', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [
        sampleTask().copyWith(
          day: mapWednesday,
          dueDay: mapWednesday,
          status: TaskStatus.done,
          doneOnDay: () => mapWednesday,
        ),
      ],
      overrides: [opensOnHeatmap],
    );
    await clickOnDay(tester, mapWednesday);

    await clickOn(tester, detailPart('openBoard'));
    await settleLayer(tester);

    expect(container.read(viewProvider), AppView.board);
    expect(container.read(openDayProvider), mapWednesday);
    expect(heatmapBox, findsNothing);
    expect(cardPart('t1'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('no task is selected by the keys, and the ones of a task do '
      'nothing to it', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [sampleTask()],
      overrides: [opensOnHeatmap],
    );

    for (final character in ['j', 'x', 'L', 'd']) {
      await pressInApp(tester, writes(character));
    }

    expect(container.read(selectedTaskProvider), isNull);
    expect(container.read(openLayerProvider), isNull);
    final task = await pumpUntilDone(
      tester,
      () => container.read(tasksRepositoryProvider).find('t1'),
    );
    expect(task?.status, TaskStatus.todo);
  }, variant: onWindows);

  testWidgets('the panel of the notes opens over it, and closes back to '
      'it', (tester) async {
    await pumpNotes(tester, isOpen: false, overrides: [opensOnHeatmap]);
    final box = tester.getRect(heatmapBox);

    await pressInApp(tester, writes('b'));
    expect(notesPanel, findsOneWidget);
    expect(tester.getRect(heatmapBox), box);

    await tester.tapAt(blankOfPanel);
    await settleLayer(tester);
    await pressInApp(tester, writes('b'));
    expect(notesPanel, findsNothing);
    expect(heatmapBox, findsOneWidget);
  }, variant: onWindows);

  testWidgets('a new task is written over it, and the map counts it', (
    tester,
  ) async {
    await pumpDay(
      tester,
      heatChoice: const HeatChoice(unit: HeatUnit.day),
      overrides: [opensOnHeatmap],
    );
    final before = heatmapOnScreen(tester);

    await pressInApp(tester, writes('n'));
    expect(formBox, findsOneWidget);
    await writeText(tester, 'Podar a roseira');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(heatmapBox, findsOneWidget);
    expect(before, isNotNull);
    expect(heatmapOnScreen(tester), isNot(before));
    expect(detailPart('task:0'), findsOneWidget);
  }, variant: onWindows);
}
