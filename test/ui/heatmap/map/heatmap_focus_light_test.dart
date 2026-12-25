import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/heatmap/cell_edges.dart';
import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_heatmap_map.dart';

void main() {
  // The stretch that the focus lights is the one of the open day, which is
  // always whole: what comes and goes is the line inside its days.
  testWidgets('the line comes little by little with the focus, and goes away '
      'with it', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final heatmap = measuredHeatmap();
    final tints = TerminalTints(clayPalette(Tone.dark), Tone.dark);
    // A day that has come, in the month of the open one.
    final day = Day(2026, 12, 15);
    final ground = tints.heatLevels[heatmap.levelOf(day)];
    Future<void> expectLit(double share) {
      final line = fadeColor(tints.litCellLine, share);
      return expectCell(
        tester,
        day,
        line: Color.alphaBlend(line, ground),
        ground: ground,
      );
    }

    // The focus moves before the frame is asked for: a pump alone could draw
    // nothing.
    Future<void> pumpFirstFrame() async {
      await tester.idle();
      await tester.pump();
    }

    const half = Duration(milliseconds: 80);
    final halfway = Curves.ease.transform(0.5);
    await pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);
    final before = await capturePng(tester);

    focus.requestFocus();
    await pumpFirstFrame();
    await expectLit(0);
    await tester.pump(half);
    await expectLit(halfway);
    await tester.pumpAndSettle();
    await expectLit(1);

    focus.unfocus();
    await pumpFirstFrame();
    await expectLit(1);
    await tester.pump(half);
    await expectLit(1 - halfway);
    await tester.pumpAndSettle();
    expect(listEquals(await capturePng(tester), before), isTrue);
  });
}
