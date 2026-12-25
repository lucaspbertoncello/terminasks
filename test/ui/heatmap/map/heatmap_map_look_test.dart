import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/look/heatmap_state.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/pump/pump_heatmap_map.dart';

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
  'heatmapEmpty',
  'heatmapPastYear',
  'heatmapNextYear',
  'heatmapLongNames',
];

bool _isOfMap(String path) {
  return {'map', 'grid', 'month', 'weekday'}.contains(path.split(':').first);
}

void main() {
  for (final tone in Tone.values) {
    for (final name in _states) {
      testWidgets('$name is as today in the ${tone.name} tone', (tester) async {
        final state = heatmapState(name);

        final differences = await compareHeatmapMap(
          tester,
          state,
          tone: tone,
          covers: state.look.parts.keys.where(_isOfMap).toSet(),
        );

        expect(differences, isEmpty);
      });
    }

    for (final month in ['month:2026-05', 'month:2026-12']) {
      testWidgets('$month is as today under the mouse, ${tone.name}', (
        tester,
      ) async {
        final state = heatmapState('heatmapHover');
        await pumpMeasuredMap(tester, state, tone: tone);
        final mouse = await addMouse(tester);

        await mouse.moveTo(tester.getCenter(heatmapMonth(month.split(':')[1])));
        await tester.pump();

        expect(
          await lookDifferences(
            tester,
            state.look,
            tone: tone,
            covers: (path) => path == month,
          ),
          isEmpty,
        );
      });
    }
  }
}
