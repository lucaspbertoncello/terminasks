import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/focus/focus_ring_painter.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

import '../../../support/input/focus_ring.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

/// Just left of where the ring of the keyboard goes, around the one of the
/// selection.
Future<Color> _ring(WidgetTester tester) async {
  await tester.pumpAndSettle();
  return (await capturePixels(tester)).at(37, 54);
}

void main() {
  final colors = clayPalette(Tone.dark);

  testWidgets('a selected plate of a strip shows the ring of the keyboard '
      'too', (tester) async {
    await pumpAgendaItem(
      tester,
      samplePlate(isSelected: true),
      size: const Size(300, 28),
    );
    expect(await _ring(tester), colors.bg);

    await pressTab(tester);

    expect(await _ring(tester), colors.accent);
    final paint = tester.widget<CustomPaint>(focusRing);
    final painter = paint.foregroundPainter as FocusRingPainter;
    expect(painter.cornerRadius, TerminalCorners.panel);
  });
}
