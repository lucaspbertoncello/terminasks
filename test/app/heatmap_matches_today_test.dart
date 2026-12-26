import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/look/heatmap_state.dart';
import '../support/look/look_differences.dart';
import '../support/look/today_look.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/heatmap_steps.dart';
import '../support/pump/pump_heatmap_tools.dart';

/// The state in which only what is under the mouse was measured, in one place
/// after the other.
const String _hover = 'heatmapHover';

/// Where the mouse was in it. What is inside each one was measured too.
const List<String> _underTheMouse = [
  'previousYear',
  'nextYear',
  'measure:hours',
  'measure:done',
  'unit:week',
  'categories',
  'month:2026-05',
  'month:2026-12',
  'openBoard',
];

/// What was measured in [state], as the whole app has it: the day above the
/// heatmap has a summary too.
TodayLook _lookOf(String state) {
  return heatmapState(state).look.within('heatmap', 'summary');
}

bool _isIn(String part, String path) {
  return path == part || path.startsWith('$part/');
}

void main() {
  for (final tone in Tone.values) {
    for (final state in heatmapStateNames()) {
      if (state != _hover) {
        testWidgets('all of $state is as today, in ${tone.code}', (
          tester,
        ) async {
          // The one of the tip falls on the days around it.
          await withShadows(() async {
            await pumpHeatmapState(tester, state, tone: tone);

            final differences = await lookDifferences(
              tester,
              _lookOf(state),
              tone: tone,
              covers: (_) => true,
            );

            expect(differences, isEmpty);
          });
        }, variant: onWindows);
      }
    }

    testWidgets('what is under the mouse is as today, in ${tone.code}', (
      tester,
    ) async {
      final mouse = await pumpHeatmapState(tester, _hover, tone: tone);
      final look = _lookOf(_hover);

      for (final part in _underTheMouse) {
        await mouse.moveTo(tester.getCenter(toolsPart(part)));
        await tester.pump();
        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => _isIn(part, path),
        );

        expect(differences, isEmpty, reason: part);
      }
    }, variant: onWindows);
  }

  test('nothing that was measured under the mouse is left out', () {
    expect([
      for (final path in _lookOf(_hover).parts.keys)
        if (!_underTheMouse.any((part) => _isIn(part, path))) path,
    ], isEmpty);
  });
}
