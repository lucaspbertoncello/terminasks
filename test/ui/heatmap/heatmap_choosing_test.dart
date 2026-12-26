import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/database/category_scene.dart' show health, house;
import '../../support/input/click_on.dart';
import '../../support/input/has_focus.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_filter_bar.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/pump/pump_heatmap_tools.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/tasks/sample_task.dart';

/// Longer than the list takes to open or to close.
const Duration _listMotion = Duration(seconds: 1);

/// The heatmap with a done task of [house], and [house] and [health] as the
/// categories, of which the ones of [chosen] count.
Future<ProviderContainer> _pumpHouse(
  WidgetTester tester, {
  Set<String> chosen = const {},
  RecordedSounds? sounds,
}) {
  final done = sampleTask().copyWith(
    status: TaskStatus.done,
    categoryId: () => house.id,
  );
  return pumpHeatmap(
    tester,
    tasks: [done],
    categories: [house, health],
    choice: HeatChoice(
      filter: chosen.fold(
        BoardFilter.empty,
        (filter, code) => filter.toggled(FilterFacet.category, code),
      ),
    ),
    playSound: (sounds ?? RecordedSounds()).play,
  );
}

/// How many are done in the stretch.
String? _doneOnScreen(WidgetTester tester) {
  return heatmapOnScreen(tester)?.stats.first.value;
}

/// What the button of the categories says.
String? _chosenText(WidgetTester tester) {
  final value = find.descendant(
    of: toolsPart('categories'),
    matching: find.byKey(const ValueKey('value')),
  );
  final text = find.descendant(
    of: value,
    matching: find.byType(Text),
    matchRoot: true,
  );
  return tester.widget<Text>(text).data;
}

void main() {
  for (final (part, choice) in [
    ('measure:hours', const HeatChoice(measure: HeatMeasure.hours)),
    ('unit:year', const HeatChoice(unit: HeatUnit.year)),
  ]) {
    testWidgets('a click on $part changes the choice and the map, and is '
        'heard, also when it is already chosen', (tester) async {
      final sounds = RecordedSounds();
      final container = await _pumpHouse(tester, sounds: sounds);

      await clickInHeatmap(tester, toolsPart(part));

      expect(container.read(heatChoiceProvider), choice);
      expect(heatmapOnScreen(tester)?.choice, choice);
      expect(toolsOnScreen(tester).choice, choice);
      expect(sounds.asked, [AppSound.tick]);

      await clickInHeatmap(tester, toolsPart(part));
      expect(container.read(heatChoiceProvider), choice);
      expect(sounds.asked, [AppSound.tick, AppSound.tick]);
    });
  }

  testWidgets('the list of the categories opens with a sound and the counts, '
      'and what is chosen in it counts at once', (tester) async {
    final sounds = RecordedSounds();
    final container = await _pumpHouse(tester, sounds: sounds);

    await clickOn(tester, toolsPart('categories'));
    await tester.pump(_listMotion);
    expect(container.read(openFacetProvider)?.facet, FilterFacet.category);
    expect(hasFocus(tester, filterOption(0)), isTrue);
    expect(toolsOnScreen(tester).counts[house.id], 1);

    await clickOn(tester, filterOption(2));
    await tester.pump();
    expect(_doneOnScreen(tester), '0');
    expect(toolsOnScreen(tester).counts[house.id], 1);

    await clickOn(tester, filterOption(0));
    await tester.pump();
    expect(_doneOnScreen(tester), '1');
    expect(sounds.asked, [AppSound.open, AppSound.tick, AppSound.tick]);

    // Also when every category already counts.
    await clickOn(tester, filterOption(0));
    await tester.pump();
    expect(sounds.asked.skip(3), [AppSound.tick]);

    await clickOn(tester, toolsPart('categories'));
    await tester.pump(_listMotion);
    expect(container.read(openFacetProvider), isNull);
    expect(filterList, findsNothing);
    expect(sounds.asked, hasLength(4));
  });

  testWidgets('a chosen category that is deleted leaves the map and the '
      'button', (tester) async {
    final container = await _pumpHouse(tester, chosen: {house.id, health.id});
    final categories = container.read(categoriesRepositoryProvider);
    expect(_doneOnScreen(tester), '1');

    await tester.runAsync(() => categories.delete(house.id));
    await waitForDatabase(tester);
    expect(_doneOnScreen(tester), '0');
    expect(_chosenText(tester), contains('saúde'));
    expect(_chosenText(tester), isNot(contains('casa')));

    await tester.runAsync(() => categories.delete(health.id));
    await waitForDatabase(tester);
    expect(_doneOnScreen(tester), '1');
    expect(_chosenText(tester), 'todas');
  });

  testWidgets('a layer that opens closes the list, also with the focus on a '
      'line of it', (tester) async {
    final container = await _pumpHouse(tester);
    await clickOn(tester, toolsPart('categories'));
    await tester.pump(_listMotion);
    expect(hasFocus(tester, filterOption(0)), isTrue);

    container.read(openLayerProvider.notifier).open(const HelpLayer());
    await tester.pump();
    await tester.pump(_listMotion);

    expect(filterList, findsNothing);
    expect(container.read(openFacetProvider), isNull);
  });
}
