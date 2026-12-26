import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../heatmap/shown_heatmap.dart';
import '../input/press_character.dart';
import '../input/turn_wheel.dart';
import 'pump_filter_bar.dart';
import 'pump_heatmap_detail.dart';
import 'pump_heatmap_tools.dart';
import 'pump_layers.dart';

/// A person in the heatmap of the whole app, with the keys and with the
/// [mouse]. Each step ends with everything in its place.
final class HeatmapPerson {
  /// Someone in front of the app that [tester] shows.
  const HeatmapPerson(this.tester, this.mouse);

  /// What holds the app.
  final WidgetTester tester;

  /// The mouse, which stays where the last step left it.
  final TestGesture mouse;

  /// Writes [character], [times] in a row.
  Future<void> write(String character, [int times = 1]) {
    return _repeat(times, () => pressCharacter(tester, character));
  }

  /// Presses [key], [times] in a row.
  Future<void> press(LogicalKeyboardKey key, [int times = 1]) {
    return _repeat(times, () => tester.sendKeyEvent(key));
  }

  /// Clicks on the part of the bar called [part].
  Future<void> choose(String part) => _click(toolsPart(part));

  /// Clicks on the name of the [month], such as `2026-05`.
  Future<void> openMonth(String month) => _click(heatmapMonth(month));

  /// Clicks on the lines of the open list of categories that have these
  /// [indexes].
  Future<void> pick(List<int> indexes) async {
    for (final index in indexes) {
      await _click(filterOption(index));
    }
  }

  /// Turns the wheel over the summary until its end.
  Future<void> scrollToEnd() async {
    final summary = tester.getCenter(detailPart('openBoard'));
    await turnWheel(tester, summary, const Offset(0, 9999));
  }

  /// Takes the mouse to [day].
  Future<void> hover(Day day) async {
    await mouse.moveTo(cellInWindow(tester, day).center);
  }

  /// Clicks on nothing, under the names of the weekdays, which takes the focus
  /// from where it was, and then takes the mouse away.
  Future<void> letGo() async {
    final map = tester.getRect(toolsPart('map'));
    await _clickAt(map.bottomLeft + const Offset(6, -6));
    await mouse.moveTo(Offset.zero);
  }

  Future<void> _click(Finder part) => _clickAt(tester.getCenter(part));

  Future<void> _clickAt(Offset place) async {
    await mouse.moveTo(place);
    await mouse.down(place);
    await mouse.up();
    await settleLayer(tester);
  }

  Future<void> _repeat(int times, Future<bool> Function() press) async {
    for (var time = 0; time < times; time++) {
      await press();
      await tester.pump();
    }
    await settleLayer(tester);
  }
}
