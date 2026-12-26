import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/fakes/watched_tasks_repository.dart';
import '../support/heatmap/heatmap_keys.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/input/focused_name.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/pump/pump_layers.dart';
import '../support/sound/recorded_sounds.dart';

const String _categories = 'filtrar por categoria: todas';

void main() {
  // Where the button does not take the arrow, Flutter would go with it to the
  // next one.
  for (final name in [
    'Ano anterior',
    'conclusão',
    _categories,
    'abrir no quadro',
  ]) {
    testWidgets('from the button "$name", the arrow down walks the '
        'map', (tester) async {
      final container = await pumpMapOn(tester, mapWednesday);
      await tabToButton(tester, name);

      expect(await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown), isTrue);
      await settleLayer(tester);

      expect(openDayOf(tester), Day(2026, 5, 14));
      expect(isOnMap(tester), isTrue);
      expect(heatmapTip, findsOneWidget);
      expect(container.read(openFacetProvider), isNull);
      expect(filterList, findsNothing);
    }, variant: onWindows);
  }

  for (final (name, key) in [
    ('Enter', LogicalKeyboardKey.enter),
    ('the space bar', LogicalKeyboardKey.space),
  ]) {
    testWidgets('on a button, $name is of the button', (tester) async {
      final container = await pumpMapOn(tester, mapWednesday);
      await tabToButton(tester, 'horas');

      await tester.sendKeyEvent(key);
      await settleLayer(tester);

      expect(container.read(viewProvider), AppView.heatmap);
      expect(heatmapOnScreen(tester)?.choice.measure.label, 'horas');
      expect(focusedName(), 'horas');
    }, variant: onWindows);
  }

  testWidgets('on the days, the space bar and Esc do nothing, and the tip '
      'stays', (tester) async {
    final sounds = RecordedSounds();
    final container = await pumpMapOn(tester, mapWednesday, sounds: sounds);
    await clickOnDay(tester, mapWednesday);
    final text = heatmapOnScreen(tester)?.textOf(mapWednesday);
    expect(textOfTip(tester), text);
    sounds.clear();

    for (final key in [LogicalKeyboardKey.space, LogicalKeyboardKey.escape]) {
      await tester.sendKeyEvent(key);
      await settleLayer(tester);

      expect(isOnMap(tester), isTrue);
      expect(textOfTip(tester), text);
      expect(container.read(viewProvider), AppView.heatmap);
    }
    expect(sounds.asked, isEmpty);
  }, variant: onWindows);

  testWidgets('Esc keeps the focus on a button, and with the list open only '
      'closes the list', (tester) async {
    final container = await pumpMapOn(tester, mapWednesday);
    await tabToButton(tester, _categories);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);
    expect(focusedName(), _categories);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(hasFocus(tester, filterOption(0)), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(container.read(openFacetProvider), isNull);
    expect(focusedName(), _categories);
    expect(openDayOf(tester), mapWednesday);
  }, variant: onWindows);

  testWidgets('before the first map the keys open the days, and a map that '
      'arrives under a form leaves the focus in it', (tester) async {
    final lists = StreamController<List<Task>>.broadcast();
    addTearDown(lists.close);
    await pumpDay(
      tester,
      overrides: [
        opensOnHeatmap,
        watchedTasksRepository(answer: () => lists.stream),
      ],
    );
    expect(heatmapOnScreen(tester), isNull);

    await pressCharacter(tester, 'j');
    await pressInApp(tester, writes('n'));
    expect(hasFocus(tester, formBox), isTrue);
    lists.add(const []);
    await settleLayer(tester);

    expect(heatmapOnScreen(tester)?.openDay, Day(2026, 12, 25));
    expect(isOnMap(tester), isFalse);
    expect(hasFocus(tester, formBox), isTrue);
  }, variant: onWindows);
}
