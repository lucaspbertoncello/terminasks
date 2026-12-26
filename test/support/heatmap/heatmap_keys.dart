import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/heatmap/heatmap_focus_provider.dart';

import '../input/focused_name.dart';
import '../input/press_character.dart';
import '../input/press_tab.dart';
import '../input/press_with_shift.dart';
import '../pump/pump_day.dart';
import '../pump/pump_heatmap.dart';
import '../pump/pump_layers.dart';
import '../sound/recorded_sounds.dart';
import '../tasks/sample_task.dart';

/// The Wednesday that the tests open on the map, far from the ends of the year.
final Day mapWednesday = Day(2026, 5, 13);

/// A key of a test, by its name: how it is pressed.
typedef NamedPress = (String name, Future<void> Function(WidgetTester tester));

/// The key that writes [character].
NamedPress writes(String character) {
  return (character, (tester) => pressCharacter(tester, character));
}

/// The [key], which writes nothing.
NamedPress presses(LogicalKeyboardKey key) {
  return (key.keyLabel, (tester) => tester.sendKeyEvent(key));
}

/// The [key] with Shift held down.
NamedPress shifts(LogicalKeyboardKey key) {
  return ('Shift+${key.keyLabel}', (tester) => pressWithShift(tester, key));
}

// More than there is to go through in the whole window.
const int _manyTabs = 60;

/// Goes with Tab to the button that the screen reader calls [name].
Future<void> tabToButton(WidgetTester tester, String name) async {
  for (var tab = 0; tab < _manyTabs && focusedName() != name; tab++) {
    await pressTab(tester);
  }
  expect(focusedName(), name);
}

/// Presses a key in the whole app, and waits for what it changes.
Future<void> pressInApp(WidgetTester tester, NamedPress key) async {
  final (_, press) = key;
  await press(tester);
  await settleLayer(tester);
}

/// Shows the whole app on the map, with [day] open, one task on the day of the
/// clock and the focus on nothing. What is heard from then on goes to [sounds].
Future<ProviderContainer> pumpMapOn(
  WidgetTester tester,
  Day day, {
  RecordedSounds? sounds,
}) async {
  final heard = sounds ?? RecordedSounds();
  final container = await pumpDay(
    tester,
    tasks: [sampleTask()],
    playSound: heard.play,
    overrides: [opensOnHeatmap],
  );
  await openOnMap(tester, day);
  heard.clear();
  return container;
}

/// Opens [day], with no key, and waits for its map.
Future<void> openOnMap(WidgetTester tester, Day day) async {
  tester.container().read(openDayProvider.notifier).open(day);
  await waitForDatabase(tester);
}

/// The day that is open.
Day openDayOf(WidgetTester tester) => tester.container().read(openDayProvider);

/// Whether the days of the map have the focus.
bool isOnMap(WidgetTester tester) {
  return tester.container().read(heatmapFocusProvider).hasPrimaryFocus;
}
