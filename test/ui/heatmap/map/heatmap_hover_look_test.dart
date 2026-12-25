import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/look/heatmap_state.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/pump/pump_heatmap_map.dart';

// The day under the mouse in each state; in the last one, the grid has the
// focus.
final Map<String, Day?> _states = {
  'heatmapHoverCell': Day(2026, 5, 13),
  'heatmapHoverFuture': Day(2026, 12, 31),
  'heatmapHoverFirst': Day(2026, 1, 1),
  'heatmapHoverSmallest': Day(2026, 12, 24),
  'heatmapHoverYear': Day(2026, 5, 13),
  'heatmapFocused': null,
};

void main() {
  for (final tone in Tone.values) {
    for (final MapEntry(key: name, value: day) in _states.entries) {
      testWidgets('$name is as today in the ${tone.name} tone', (tester) async {
        // It falls on the cells around the tip.
        await withShadows(() async {
          final differences = await compareHeatmapMap(
            tester,
            heatmapState(name),
            tone: tone,
            covers: {'grid', 'tip'},
            prepare: () async {
              if (day == null) {
                Focus.of(
                  tester.element(
                    find.descendant(
                      of: heatmapGrid,
                      matching: find.byType(CustomPaint),
                    ),
                  ),
                ).requestFocus();
              } else {
                final mouse = await addMouse(tester);
                await mouse.moveTo(cellInWindow(tester, day).center);
              }
              await tester.pump();
            },
          );

          expect(differences, isEmpty);
        });
      });
    }
  }
}
