import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/heatmap_state.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pump/pump_heatmap_tools.dart';

const List<String> _states = [
  'heatmap',
  'heatmapNotebook',
  'heatmapLaptop',
  'heatmapMedium',
  'heatmapSmallest',
  'heatmapDay',
  'heatmapDayEmpty',
  'heatmapFullDay',
  'heatmapWeek',
  'heatmapFirstWeek',
  'heatmapYear',
  'heatmapHours',
  'heatmapRate',
  'heatmapTwoCategories',
  'heatmapThreeCategories',
  'heatmapLongNames',
  'heatmapPastYear',
  'heatmapNextYear',
];

const List<String> _underTheMouse = [
  'previousYear',
  'nextYear',
  'measure:hours',
  'measure:done',
  'unit:week',
  'categories',
];

// The names of the bar and of what is in it. A state that changes little only
// measured what it changes.
final RegExp _ofTools = RegExp(
  '^(tools|previousYear|year|nextYear|measureLabel|measures|measure:|'
  'unitLabel|units|unit:|categories|legend)',
);

Set<String> _partsOfTools(HeatmapState state) {
  return state.look.parts.keys.where(_ofTools.hasMatch).toSet();
}

void main() {
  for (final tone in Tone.values) {
    for (final name in _states) {
      testWidgets('$name is as today in the ${tone.name} tone', (tester) async {
        final state = heatmapState(name);
        await pumpMeasuredTools(tester, state, tone: tone);

        final differences = await lookDifferences(
          tester,
          state.look,
          tone: tone,
          covers: _partsOfTools(state).contains,
        );

        expect(differences, isEmpty);
      });
    }

    for (final part in _underTheMouse) {
      testWidgets(
        '$part under the mouse is as today in the ${tone.name} tone',
        (tester) async {
          final hover = TodayLook.read(
            'heatmapHover',
            file: 'heatmap_look.json',
          );
          await pumpMeasuredTools(tester, heatmapState('heatmap'), tone: tone);
          final mouse = await addMouse(tester);
          await mouse.moveTo(tester.getCenter(toolsPart(part)));
          await tester.pumpAndSettle();

          final differences = await lookDifferences(
            tester,
            hover,
            tone: tone,
            covers: (path) => path == part || path.startsWith('$part/'),
          );

          expect(differences, isEmpty);
        },
      );
    }
  }
}
