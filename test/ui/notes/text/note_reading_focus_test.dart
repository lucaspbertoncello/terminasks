import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/focus_ring.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/look/shown_lines.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_note_reading.dart';

// 40 letters before a link that goes on to the second line.
final String _broken = '${'a ' * 20}[cem dez dias](https://example.com)';

void main() {
  testWidgets('the ring of a link is around each of its pieces', (
    tester,
  ) async {
    await pumpNoteReading(tester, _broken);
    final before = await capturePixels(tester);

    await pressTab(tester);
    await tester.pumpAndSettle();

    expect(hasFocus(tester, linkCalled('cem dez dias')), isTrue);
    final after = await capturePixels(tester);
    final text = shownTexts(tester).single;
    final pieces = unitsAt(text, 40, 52);
    expect(pieces, hasLength(2));
    for (final piece in pieces) {
      final x = piece.left.toInt() + 13;
      // The link has a pixel over the letters and one under them, and the ring
      // is 2 px away.
      final [top, bottom] = [piece.top.toInt() - 2, piece.top.toInt() + 24];
      expect(after.at(x, top), isNot(before.at(x, top)));
      expect(after.at(x, bottom), isNot(before.at(x, bottom)));
    }
    // Between the two pieces, at the start of the first line.
    expect(after.at(100, 38), before.at(100, 38));
  });

  testWidgets('a click gives the focus to a link and to a box, with no ring', (
    tester,
  ) async {
    await pumpNoteReading(tester, '[a b](https://example.com)\n[ ] a');

    await tester.tapAt(letterAt(tester, 0, 0), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, linkCalled('a b')), isTrue);
    expect(linkPainter(tester, 'a b').hasRing, isFalse);

    await tester.tapAt(letterAt(tester, 1, 0), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, boxOfLine(1)), isTrue);
    expect(focusRing, findsNothing);
  });

  for (final (body, ring) in const [
    ('[ ] a', Rect.fromLTWH(18, 18, 45, 19)),
    ('[x] a', Rect.fromLTWH(18, 16, 27, 24)),
  ]) {
    testWidgets('the box of "$body" has the common ring by the keyboard', (
      tester,
    ) async {
      await pumpNoteReading(tester, body);

      await pressTab(tester);
      await tester.pumpAndSettle();

      expect(focusRing, findsOneWidget);
      expect(tester.getRect(focusRing), ring);
    });
  }
}
