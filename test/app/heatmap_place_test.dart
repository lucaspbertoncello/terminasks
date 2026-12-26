import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/look/heatmap_state.dart';
import '../support/look/look_differences.dart';
import '../support/motion/reduce_motion.dart';
import '../support/oracle/oracle_heat_tasks.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_heatmap.dart';

// The rest of the heatmap has tests of its own, without the app around it. Its
// summary has the name of the one of the day.
const Set<String> _boxes = {'heatmap', 'tools', 'map', 'grid'};

void main() {
  for (final tone in Tone.values) {
    for (final name in ['heatmap', 'heatmapSmallest']) {
      testWidgets('$name is where today has it in the app, below the switcher, '
          'in ${tone.code}', (tester) async {
        final state = heatmapState(name);
        final store = oracleHeatStore();
        reduceMotion(tester);
        await pumpDay(
          tester,
          tasks: store.tasks,
          removed: store.removed,
          parts: store.parts,
          categories: state.categories,
          tone: tone,
          physicalSize: state.window,
          overrides: [opensOnHeatmap],
        );

        final differences = await lookDifferences(
          tester,
          state.look,
          tone: tone,
          covers: (path) => _boxes.contains(path) || path.startsWith('views'),
        );

        expect(state.look.parts, contains('views/view:heatmap'));
        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }
}
