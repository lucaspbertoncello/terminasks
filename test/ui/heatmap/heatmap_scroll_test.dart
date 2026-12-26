import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/heatmap/heatmap_focus_provider.dart';

import '../../support/input/has_focus.dart';
import '../../support/input/press_tab.dart';
import '../../support/input/turn_wheel.dart';
import '../../support/motion/reduce_motion.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/pump/pump_heatmap_detail.dart';

void main() {
  testWidgets('another day takes the summary back to its top, in the year on '
      'the screen and in another', (tester) async {
    reduceMotion(tester);
    await pumpHeatmap(tester, physicalSize: const Size(980, 640));
    final top = tester.getRect(detailPart('title'));

    for (final open in [
      () => clickOnDay(tester, Day(2026, 5, 13)),
      () => tester.tap(find.byKey(const ValueKey('previousYear'))),
    ]) {
      await turnWheel(
        tester,
        tester.getCenter(detailPart('summary')),
        const Offset(0, 200),
      );
      expect(detailScroll(tester).pixels, 200);

      await open();
      await waitForDatabase(tester);

      expect(detailScroll(tester).pixels, 0);
      expect(tester.getRect(detailPart('title')).top, top.top);
    }
  });

  testWidgets('Tab goes from the days to the summary, also when it is '
      'scrolled', (tester) async {
    reduceMotion(tester);
    final container = await pumpHeatmap(
      tester,
      physicalSize: const Size(980, 640),
    );
    await turnWheel(
      tester,
      tester.getCenter(detailPart('summary')),
      const Offset(0, 200),
    );
    container.read(heatmapFocusProvider).requestFocus();
    await tester.pump();

    await pressTab(tester);

    expect(hasFocus(tester, detailPart('openBoard')), isTrue);
  });
}
