import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/panel/notes_panel_frame.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _panel = find.byKey(const ValueKey('notes'));
const Key _head = ValueKey('head');
const Key _child = ValueKey('child');

// Read in `list-dark.png` and `list-light.png`, on the row 1030, where only
// the board is behind the panel.
const Map<Tone, Map<int, Color>> _shadowToday = {
  Tone.dark: {
    1300: Color(0xFF1F1E1D),
    1400: Color(0xFF1E1D1C),
    1424: Color(0xFF1D1C1B),
    1436: Color(0xFF1C1C1B),
  },
  Tone.light: {
    1300: Color(0xFFFAF9F5),
    1400: Color(0xFFFAF9F5),
    1424: Color(0xFFF7F5F1),
    1436: Color(0xFFF4F3EE),
  },
};

/// A panel in a room [width] wide, at the corner of the screen.
Future<void> _pumpFrame(
  WidgetTester tester, {
  double width = 1000,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        height: 600,
        child: const Align(
          alignment: Alignment.topRight,
          child: NotesPanelFrame(
            head: SizedBox(key: _head, height: 48),
            child: SizedBox.expand(key: _child),
          ),
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

void main() {
  testWidgets('is 480 px wide, the head above and the rest below', (
    tester,
  ) async {
    await _pumpFrame(tester);

    expect(tester.getRect(_panel), const Rect.fromLTWH(520, 0, 480, 600));
    expect(
      tester.getRect(find.byKey(_head)),
      const Rect.fromLTWH(521, 0, 479, 48),
    );
    expect(
      tester.getRect(find.byKey(_child)),
      const Rect.fromLTWH(521, 48, 479, 552),
    );
  });

  testWidgets('takes the whole of a room that is narrower', (tester) async {
    await _pumpFrame(tester, width: 300);

    expect(tester.getRect(_panel), const Rect.fromLTWH(0, 0, 300, 600));
  });

  testWidgets('is called Notas for the screen reader', (tester) async {
    await _pumpFrame(tester);

    expect(tester.getSemantics(_panel), isSemantics(label: 'Notas'));
  });

  for (final tone in Tone.values) {
    testWidgets('its ground, border and shadow are those of today, in '
        '${tone.code}', (tester) async {
      await withShadows(() async {
        final look = TodayLook.read('list', file: 'notes_look.json');
        await pumpLook(
          tester,
          look,
          const NotesPanelFrame(head: SizedBox(), child: SizedBox()),
          at: look.parts['notes']!.rect,
          tone: tone,
          fills: true,
        );

        final colors = clayPalette(tone);
        expect(groundOf(tester, _panel), colors.bg1);
        final photo = await capturePixels(tester);
        expect(photo.at(1440, 543), colors.line2);
        expect(photo.at(1442, 544), colors.bg1);
        for (final MapEntry(key: x, value: today)
            in _shadowToday[tone]!.entries) {
          expect(
            isCloseColor(photo.at(x, 1030), today, 2),
            isTrue,
            reason:
                'at $x: ${colorCode(photo.at(x, 1030))}, '
                'not ${colorCode(today)}',
          );
        }
      });
    });
  }

  testWidgets('its boxes fill whole pixels at 1.25', (tester) async {
    await _pumpFrame(tester, pixelRatio: 1.25);

    expectWholePixels([
      tester.getRect(_panel),
      tester.getRect(find.byKey(_child)),
    ], 1.25);
  });
}
