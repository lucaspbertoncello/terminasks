import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/look/heatmap_state.dart';
import '../../support/look/look_differences.dart';
import '../../support/motion/reduce_motion.dart';
import '../../support/oracle/oracle_heat_tasks.dart';
import '../../support/pump/pump_heatmap.dart';

// The three parts have tests of their own for what is in them. The grid shows
// that what the database has is what was measured.
const Set<String> _parts = {'heatmap', 'tools', 'map', 'grid', 'summary'};

void main() {
  for (final tone in Tone.values) {
    for (final name in [
      'heatmap',
      'heatmapNotebook',
      'heatmapLaptop',
      'heatmapMedium',
      'heatmapSmallest',
    ]) {
      testWidgets('$name is as today in the ${tone.name} tone', (tester) async {
        final state = heatmapState(name);
        final store = oracleHeatStore();
        reduceMotion(tester);
        await pumpHeatmap(
          tester,
          tasks: store.tasks,
          removed: store.removed,
          parts: store.parts,
          categories: state.categories,
          tone: tone,
          physicalSize: state.window,
        );

        final differences = await lookDifferences(
          tester,
          state.look,
          tone: tone,
          covers: _parts.contains,
        );

        expect(differences, isEmpty);
      });
    }
  }
}
