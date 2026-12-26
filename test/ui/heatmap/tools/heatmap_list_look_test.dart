import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/heatmap_state.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/pump/pump_filter_list.dart';
import '../../../support/pump/pump_heatmap_tools.dart';

// Each state of the list, the one that has its bar, and how far the arrows
// went.
const List<(String, String, int)> _states = [
  ('heatmapList', 'heatmap', 0),
  ('heatmapListChosen', 'heatmap', 2),
  ('heatmapListLongNames', 'heatmapSmallest', 0),
];

void main() {
  for (final tone in Tone.values) {
    for (final (name, placedAs, arrows) in _states) {
      testWidgets('$name is as today in the ${tone.name} tone', (tester) async {
        final state = heatmapState(name);
        await pumpMeasuredTools(tester, state, placedAs: placedAs, tone: tone);
        // As it was measured: the mouse opened it and stayed on the button.
        final mouse = await addMouse(tester);
        final button = tester.getCenter(toolsPart('categories'));
        await mouse.moveTo(button);
        await mouse.down(button);
        await mouse.up();
        await tester.pumpAndSettle();
        for (var step = 0; step < arrows; step++) {
          await pressAndSettle(tester, LogicalKeyboardKey.arrowDown);
        }

        final differences = await lookDifferences(
          tester,
          state.look,
          tone: tone,
          // The one of the long names also measured the bar that scrolls below.
          covers: (path) =>
              path.startsWith('categories') || path.startsWith('filterList'),
        );

        expect(differences, isEmpty);
      });
    }
  }
}
