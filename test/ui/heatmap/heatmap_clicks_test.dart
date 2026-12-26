import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../../support/heatmap/measured_heatmap.dart';
import '../../support/heatmap/shown_heatmap.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/pump/pump_heatmap_detail.dart';
import '../../support/pump/pump_heatmap_tools.dart';
import '../../support/sound/recorded_sounds.dart';

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  testWidgets('a click on a day opens it, and the map goes with '
      'it', (tester) async {
    final container = await pumpHeatmap(tester, playSound: sounds.play);
    final day = Day(2026, 5, 13);

    await clickOnDay(tester, day);

    expect(container.read(openDayProvider), day);
    expect(heatmapOnScreen(tester)?.openDay, day);
    expect(sounds.asked, [AppSound.navigate]);
  });

  testWidgets('a click on the open day does nothing', (tester) async {
    final container = await pumpHeatmap(tester, playSound: sounds.play);
    final before = heatmapOnScreen(tester);

    await clickOnDay(tester, measuredToday);

    expect(before, isNotNull);
    expect(heatmapOnScreen(tester), same(before));
    expect(container.read(openDayProvider), measuredToday);
    expect(sounds.asked, isEmpty);
  });

  testWidgets('the name of another month opens its first day, and a click '
      'chooses months from then on', (tester) async {
    final container = await pumpHeatmap(
      tester,
      choice: const HeatChoice(unit: HeatUnit.week),
      playSound: sounds.play,
    );

    await clickInHeatmap(tester, heatmapMonth('2026-05'));

    expect(container.read(openDayProvider), Day(2026, 5, 1));
    expect(container.read(heatChoiceProvider).unit, HeatUnit.month);
    expect(heatmapOnScreen(tester)?.title, 'maio de 2026');
    expect(sounds.asked, [AppSound.navigate]);
  });

  testWidgets('the name of the open month chooses it, leaves the day open and '
      'is heard', (tester) async {
    final container = await pumpHeatmap(
      tester,
      choice: const HeatChoice(unit: HeatUnit.day),
      playSound: sounds.play,
    );

    await clickInHeatmap(tester, heatmapMonth('2026-12'));

    expect(container.read(openDayProvider), measuredToday);
    expect(heatmapOnScreen(tester)?.title, 'dezembro de 2026');
    expect(sounds.asked, [AppSound.tick]);
  });

  for (final (arrow, from, to) in [
    ('previousYear', measuredToday, Day(2025, 12, 24)),
    ('nextYear', measuredToday, Day(2027, 12, 24)),
    ('previousYear', Day(2024, 2, 29), Day(2023, 2, 28)),
    ('previousYear', Day(1, 5, 13), Day(1, 5, 13)),
    ('nextYear', Day(9998, 5, 13), Day(9998, 5, 13)),
  ]) {
    testWidgets('$arrow goes from $from to $to, and is heard', (tester) async {
      final container = await pumpHeatmap(tester, playSound: sounds.play);
      container.read(openDayProvider.notifier).open(from);
      await waitForDatabase(tester);
      expect(toolsOnScreen(tester).year, from.year);
      sounds.clear();

      await clickInHeatmap(tester, toolsPart(arrow));

      expect(container.read(openDayProvider), to);
      expect(heatmapOnScreen(tester)?.openDay, to);
      expect(toolsOnScreen(tester).year, to.year);
      expect(sounds.asked, [
        if (from == to) AppSound.tick else AppSound.navigate,
      ]);
    });
  }

  testWidgets('the button of the summary goes to the board, on the same '
      'day', (tester) async {
    final container = await pumpHeatmap(
      tester,
      overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
    );
    await clickOnDay(tester, Day(2026, 5, 13));

    await clickInHeatmap(tester, detailPart('openBoard'));

    expect(container.read(viewProvider), AppView.board);
    expect(container.read(openDayProvider), Day(2026, 5, 13));
    // The notice of the view leaves.
    await tester.pump(const Duration(seconds: 5));
  });
}
