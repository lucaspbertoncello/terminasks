import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/heatmap/detail/heatmap_detail.dart';

import '../../support/pump/pump_heatmap.dart';

void main() {
  for (final (window, isNarrow) in [(1100.0, true), (1101.0, false)]) {
    testWidgets('in a window of ${window.toInt()} px the bar and the summary '
        'are ${isNarrow ? '' : 'not '}narrow', (tester) async {
      await pumpHeatmap(tester, physicalSize: Size(window, 720));

      expect(tester.getSize(heatmapBox).width, window - 32);
      expect(toolsOnScreen(tester).isNarrow, isNarrow);
      final detail = tester.widget<HeatmapDetail>(find.byType(HeatmapDetail));
      expect(detail.isNarrow, isNarrow);
    });
  }

  testWidgets('what is inside is cut at the corners, inside the '
      'border', (tester) async {
    await pumpHeatmap(tester);

    final clip = find.descendant(
      of: heatmapBox,
      matching: find.byType(ClipRRect),
    );
    expect(
      tester.widget<ClipRRect>(clip.first).borderRadius,
      BorderRadius.circular(5),
    );
    expect(tester.getRect(clip.first), tester.getRect(heatmapBox).deflate(1));
  });

  testWidgets('the screen reader calls it Heatmap, apart from what it '
      'has', (tester) async {
    await pumpHeatmap(tester);

    expect(find.semantics.byLabel('Heatmap'), findsOne);
    expect(find.semantics.byLabel('Ano anterior'), findsOne);
  });
}
