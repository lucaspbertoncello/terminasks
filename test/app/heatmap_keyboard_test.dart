import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/filters/open_facet_provider.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/views/view_provider.dart';

import '../support/heatmap/heatmap_keys.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/input/focused_name.dart';
import '../support/input/is_with_frame.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_heatmap.dart';
import '../support/pump/pump_layers.dart';
import '../support/sound/recorded_sounds.dart';

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  for (final ((name, press), days) in [
    (presses(LogicalKeyboardKey.arrowDown), 1),
    (presses(LogicalKeyboardKey.arrowUp), -1),
    (presses(LogicalKeyboardKey.arrowRight), 7),
    (presses(LogicalKeyboardKey.arrowLeft), -7),
    (shifts(LogicalKeyboardKey.arrowDown), 1),
    (shifts(LogicalKeyboardKey.arrowUp), -1),
    (writes('j'), 1),
    (writes('k'), -1),
    (writes('l'), 7),
    (writes('h'), -7),
  ]) {
    testWidgets('$name opens the day $days away, and the days get the focus '
        'with the tip on it from the start', (tester) async {
      await pumpMapOn(tester, mapWednesday, sounds: sounds);
      final there = mapWednesday.addDays(days);

      await press(tester);
      expect(openDayOf(tester), there);
      final told = <String?>{};
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump();
        told.add(textOfTip(tester));
      }

      expect(isOnMap(tester), isTrue);
      expect(heatmapOnScreen(tester)?.openDay, there);
      final text = heatmapOnScreen(tester)?.textOf(there);
      expect(told.difference({null}), {text});
      expect(textOfTip(tester), text);
      expect(sounds.asked, [AppSound.navigate]);
    }, variant: onWindows);
  }

  testWidgets('where there is no day to go to, the arrow is only heard', (
    tester,
  ) async {
    final first = Day(2026, 1, 1);
    await pumpMapOn(tester, first, sounds: sounds);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await settleLayer(tester);

    expect(openDayOf(tester), first);
    expect(isWithFrame(), isTrue);
    expect(heatmapTip, findsNothing);
    expect(sounds.asked, [AppSound.tick]);
  }, variant: onWindows);

  testWidgets('the keys of a card and of the ends of a column are only '
      'heard', (tester) async {
    final container = await pumpMapOn(tester, mapWednesday, sounds: sounds);

    for (final (name, press) in [
      writes('x'),
      presses(LogicalKeyboardKey.space),
      writes('d'),
      presses(LogicalKeyboardKey.delete),
      shifts(LogicalKeyboardKey.arrowLeft),
      shifts(LogicalKeyboardKey.arrowRight),
      writes('H'),
      writes('L'),
      writes('g'),
      writes('G'),
    ]) {
      sounds.clear();
      await press(tester);
      await settleLayer(tester);

      expect(sounds.asked, [AppSound.tick], reason: name);
      expect(openDayOf(tester), mapWednesday, reason: name);
      expect(container.read(viewProvider), AppView.heatmap, reason: name);
      expect(container.read(openLayerProvider), isNull, reason: name);
      expect(isWithFrame(), isTrue, reason: name);
    }
  }, variant: onWindows);

  testWidgets('the keys of the filters and of the hours do nothing', (
    tester,
  ) async {
    final container = await pumpMapOn(tester, mapWednesday, sounds: sounds);
    final before = heatmapOnScreen(tester);

    for (final (_, press) in ['/', 'f', 'F', '+', '-', '0'].map(writes)) {
      await press(tester);
      await settleLayer(tester);
    }

    expect(before, isNotNull);
    expect(heatmapOnScreen(tester), same(before));
    expect(container.read(openFacetProvider), isNull);
    expect(isWithFrame(), isTrue);
    expect(sounds.asked, isEmpty);
  }, variant: onWindows);

  testWidgets('the keys of the days open them, and the focus stays where it '
      'is', (tester) async {
    await pumpMapOn(tester, mapWednesday, sounds: sounds);
    await tabToButton(tester, 'horas');

    for (final (character, day) in [
      ('[', Day(2026, 5, 12)),
      (']', Day(2026, 5, 14)),
      ('{', Day(2026, 5, 6)),
      ('}', Day(2026, 5, 20)),
      ('1', Day(2026, 5, 11)),
      ('7', Day(2026, 5, 17)),
      ('t', Day(2026, 12, 24)),
    ]) {
      await openOnMap(tester, mapWednesday);
      await pressInApp(tester, writes(character));

      expect(openDayOf(tester), day, reason: character);
      expect(heatmapOnScreen(tester)?.openDay, day, reason: character);
      expect(focusedName(), 'horas', reason: character);
    }
  }, variant: onWindows);
}
