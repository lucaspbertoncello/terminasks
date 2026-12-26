import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/focus_task.dart';
import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_until_done.dart';
import '../support/pump/pump_view_switcher.dart';
import '../support/tasks/sample_task.dart';

/// Presses the key that writes [character], and waits for what it changes.
Future<void> _press(WidgetTester tester, String character) async {
  await pressCharacter(tester, character);
  await settleLayer(tester);
}

/// Clicks on the option of [view], and waits for what it changes.
Future<void> _choose(WidgetTester tester, AppView view) async {
  await clickOn(tester, viewOption(view));
  await settleLayer(tester);
}

/// The whole app on the board, with `t1` selected and with the focus.
Future<ProviderContainer> _pumpOnCard(WidgetTester tester) async {
  final container = await pumpDay(tester, tasks: [sampleTask()]);
  await focusTask(tester, 't1');
  expect(container.read(selectedTaskProvider), 't1');
  expect(hasFocus(tester, cardPart('t1')), isTrue);
  return container;
}

void main() {
  for (final (name, go, comeBack) in [
    (
      'v, and then V,',
      (WidgetTester tester) => _press(tester, 'v'),
      (WidgetTester tester) => _press(tester, 'V'),
    ),
    (
      'a click on the switcher',
      (WidgetTester tester) => _choose(tester, AppView.agenda),
      (WidgetTester tester) => _choose(tester, AppView.board),
    ),
  ]) {
    testWidgets('$name lets the selected task and its focus go, there and '
        'back, and the keys still work', (tester) async {
      final container = await _pumpOnCard(tester);

      await go(tester);

      expect(container.read(viewProvider), AppView.agenda);
      expect(container.read(selectedTaskProvider), isNull);
      expect(isWithFrame(), isTrue);

      await focusTask(tester, 't1');
      container.read(selectedTaskProvider.notifier).select('t1');
      expect(hasFocus(tester, agendaBlock('t1')), isTrue);
      await comeBack(tester);

      expect(container.read(viewProvider), AppView.board);
      expect(container.read(selectedTaskProvider), isNull);
      expect(isWithFrame(), isTrue);
      await _press(tester, 'j');
      expect(container.read(selectedTaskProvider), 't1');
    }, variant: onWindows);
  }

  testWidgets('the question of a deletion leaves with the view, and s deletes '
      'nothing', (tester) async {
    const question =
        'excluir "Regar as plantas"? s confirma, outra tecla cancela';
    final container = await _pumpOnCard(tester);
    await _press(tester, 'd');
    expect(find.text(question), findsOneWidget);

    await _choose(tester, AppView.agenda);

    expect(container.read(viewProvider), AppView.agenda);
    expect(container.read(openLayerProvider), isNull);
    expect(find.text(question), findsNothing);
    await _press(tester, 's');
    final task = await pumpUntilDone(
      tester,
      () => container.read(tasksRepositoryProvider).find('t1'),
    );
    expect(task, isNotNull);
  }, variant: onWindows);

  testWidgets('the list of a filter leaves with the board, and does not come '
      'back with it', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    await _press(tester, 'f');
    expect(filterList, findsOneWidget);
    expect(hasFocus(tester, filterOption(0)), isTrue);

    await _press(tester, 'v');
    expect(container.read(viewProvider), AppView.agenda);
    expect(container.read(openFacetProvider), isNull);
    expect(isWithFrame(), isTrue);

    await _press(tester, 'V');
    expect(container.read(viewProvider), AppView.board);
    expect(filterList, findsNothing);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('the focus stays on the switcher, and Tab goes on from it', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    final agenda = viewOption(AppView.agenda);
    for (var tabs = 0; tabs < 30 && !hasFocus(tester, agenda); tabs++) {
      await pressTab(tester);
    }

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(container.read(viewProvider), AppView.agenda);
    expect(hasFocus(tester, agenda), isTrue);
    await pressTab(tester);
    expect(hasFocus(tester, viewOption(AppView.heatmap)), isTrue);
    await pressTab(tester);
    final focused = FocusManager.instance.primaryFocus?.context;
    expect(
      find.descendant(
        of: agendaPane,
        matching: find.byElementPredicate((element) => element == focused),
      ),
      findsOneWidget,
    );
  }, variant: onWindows);
}
