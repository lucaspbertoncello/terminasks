import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/input/focus_task.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_view_switcher.dart';
import '../support/tasks/agenda_tasks.dart';
import '../support/tasks/sample_task.dart';

const LogicalKeyboardKey _v = LogicalKeyboardKey.keyV;

/// Presses the key that writes [character], and waits for what it changes.
Future<void> _press(WidgetTester tester, String character) async {
  await pressCharacter(tester, character);
  await settleLayer(tester);
}

void main() {
  testWidgets('v and V go to the other view and back', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);

    for (final character in ['v', 'V']) {
      await _press(tester, character);
      expect(container.read(viewProvider), AppView.agenda);
      expect(agendaPane, findsOneWidget);
      expect(cardPart('t1'), findsNothing);

      await _press(tester, character);
      expect(container.read(viewProvider), AppView.board);
      expect(agendaPane, findsNothing);
      expect(cardPart('t1'), findsOneWidget);
    }
  }, variant: onWindows);

  testWidgets('the marker of the switcher slides to the view that v puts on '
      'screen', (tester) async {
    await pumpDay(tester);
    double optionLeft(AppView view) => tester.getRect(viewOption(view)).left;

    // To the agenda and back: the switcher is the same one on both.
    for (final (from, to) in [
      (AppView.board, AppView.agenda),
      (AppView.agenda, AppView.board),
    ]) {
      await pressCharacter(tester, 'v');
      await tester.pump();
      // Half of viewSlide.
      await tester.pump(const Duration(milliseconds: 170));

      final [start, end] = [optionLeft(from), optionLeft(to)]..sort();
      expect(
        tester.getRect(viewMarker).left,
        allOf(greaterThan(start), lessThan(end)),
      );
      await settleLayer(tester);
      expect(tester.getRect(viewMarker).left, optionLeft(to));
    }
  }, variant: onWindows);

  testWidgets('holding v changes the view only once', (tester) async {
    final container = await pumpDay(tester);

    await tester.sendKeyDownEvent(_v, character: 'v');
    await tester.sendKeyRepeatEvent(_v, character: 'v');
    expect(container.read(viewProvider), AppView.agenda);
    await tester.sendKeyRepeatEvent(_v, character: 'v');
    expect(container.read(viewProvider), AppView.agenda);
    await tester.sendKeyUpEvent(_v);
    await settleLayer(tester);

    expect(container.read(viewProvider), AppView.agenda);
  }, variant: onWindows);

  testWidgets('with the question of a deletion open, v only cancels it', (
    tester,
  ) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    container.read(selectedTaskProvider.notifier).select('t1');
    await tester.pump();
    await _press(tester, 'd');
    expect(container.read(openLayerProvider), isA<DeleteQuestionLayer>());

    await _press(tester, 'v');

    expect(container.read(openLayerProvider), isNull);
    expect(container.read(viewProvider), AppView.board);
    expect(cardPart('t1'), findsOneWidget);
    await _press(tester, 'v');
    expect(container.read(viewProvider), AppView.agenda);
  }, variant: onWindows);

  testWidgets('with the agenda on screen the line of the filters leaves, and '
      'the filter is the same when the board is back', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    container.read(boardFilterProvider.notifier).search('plantas');
    await tester.pump();
    final filter = container.read(boardFilterProvider);

    await _press(tester, 'v');

    expect(filterPart('filterLabel'), findsNothing);
    expect(filterPart('search'), findsNothing);

    await _press(tester, 'v');

    expect(container.read(boardFilterProvider), filter);
    expect(find.text('plantas'), findsOneWidget);
    expect(cardPart('t1'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('with the agenda on screen, /, f and F do nothing', (
    tester,
  ) async {
    final container = await pumpAgendaDay(tester, tasks: [sampleTask()]);
    container.read(boardFilterProvider.notifier).search('plantas');
    await tester.pump();
    final filter = container.read(boardFilterProvider);

    for (final character in ['/', 'f', 'F']) {
      expect(await pressCharacter(tester, character), isFalse);
      await settleLayer(tester);
    }

    expect(container.read(boardFilterProvider), filter);
    expect(container.read(openFacetProvider), isNull);
    expect(container.read(searchFocusProvider).hasFocus, isFalse);
  }, variant: onWindows);

  testWidgets('with the agenda on screen, the keys of the cursor change '
      'nothing', (tester) async {
    final container = await pumpAgendaDay(
      tester,
      tasks: [
        timedTask('a', start: 9, end: 10),
        timedTask('b', start: 11, end: 12),
      ],
    );
    Future<void> pressAll() async {
      for (final key in [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
      ]) {
        expect(await tester.sendKeyEvent(key), isTrue);
      }
      for (final character in ['h', 'j', 'k', 'l', 'g', 'G']) {
        expect(await pressCharacter(tester, character), isTrue);
      }
      await settleLayer(tester);
    }

    await pressAll();
    expect(container.read(selectedTaskProvider), isNull);

    container.read(selectedTaskProvider.notifier).select('a');
    await focusTask(tester, 'a');
    await pressAll();

    expect(container.read(selectedTaskProvider), 'a');
    expect(hasFocus(tester, agendaBlock('a')), isTrue);
  }, variant: onWindows);
}
