import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/filters/search_focus_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_view_switcher.dart';
import '../support/tasks/sample_task.dart';

const LogicalKeyboardKey _v = LogicalKeyboardKey.keyV;

/// Presses the key that writes [character], and waits for what it changes.
Future<void> _press(WidgetTester tester, String character) async {
  await pressCharacter(tester, character);
  await settleLayer(tester);
}

void main() {
  testWidgets('v goes through the three views and around them, and V the '
      'other way', (tester) async {
    final container = await pumpDay(tester, tasks: [sampleTask()]);
    final panes = {
      AppView.board: cardPart('t1'),
      AppView.agenda: agendaPane,
      AppView.heatmap: heatmapBox,
    };

    for (final (character, views) in [
      ('v', [AppView.agenda, AppView.heatmap, AppView.board]),
      ('V', [AppView.heatmap, AppView.agenda, AppView.board]),
    ]) {
      for (final view in views) {
        await _press(tester, character);

        expect(container.read(viewProvider), view);
        for (final MapEntry(key: other, value: pane) in panes.entries) {
          expect(pane, other == view ? findsOneWidget : findsNothing);
        }
      }
    }
  }, variant: onWindows);

  testWidgets('the marker of the switcher slides to the view that v puts on '
      'screen', (tester) async {
    await pumpDay(tester);
    double optionLeft(AppView view) => tester.getRect(viewOption(view)).left;

    // Around the three: the switcher is the same one on all of them.
    for (final (from, to) in [
      (AppView.board, AppView.agenda),
      (AppView.agenda, AppView.heatmap),
      (AppView.heatmap, AppView.board),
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

  for (final (view, go, comeBack) in [
    (AppView.agenda, 'v', 'V'),
    (AppView.heatmap, 'V', 'v'),
  ]) {
    testWidgets('with the ${view.name} on screen the line of the filters '
        'leaves, and the filter is the same when the board is back', (
      tester,
    ) async {
      final container = await pumpDay(tester, tasks: [sampleTask()]);
      container.read(boardFilterProvider.notifier).search('plantas');
      await tester.pump();
      final filter = container.read(boardFilterProvider);

      await _press(tester, go);

      expect(container.read(viewProvider), view);
      expect(filterPart('filterLabel'), findsNothing);
      expect(filterPart('search'), findsNothing);

      await _press(tester, comeBack);

      expect(container.read(boardFilterProvider), filter);
      expect(find.text('plantas'), findsOneWidget);
      expect(cardPart('t1'), findsOneWidget);
    }, variant: onWindows);

    testWidgets('with the ${view.name} on screen, /, f and F do nothing', (
      tester,
    ) async {
      final container = await pumpDay(
        tester,
        tasks: [sampleTask()],
        overrides: [initialViewProvider.overrideWithValue(view)],
      );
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
  }
}
