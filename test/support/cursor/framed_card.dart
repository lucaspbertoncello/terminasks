import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../pixels/capture_pixels.dart';
import '../pump/pump_cards.dart';

/// How far the outside of the border of the cursor is from the card.
const double cursorGap = 4;

/// Whether the whole border of the cursor is around the card [id] in the photo
/// of the screen, which has one physical pixel in each logical one, in the dark
/// tone.
Future<bool> isFramed(WidgetTester tester, String id) {
  return isFramedAt(tester, tester.getRect(cardPart(id)).inflate(cursorGap));
}

/// The same for a cursor whose outside is [border], which is on whole pixels,
/// in [tone].
Future<bool> isFramedAt(
  WidgetTester tester,
  Rect border, {
  Tone tone = Tone.dark,
}) async {
  final photo = await capturePixels(tester);
  final Offset(dx: x, dy: y) = border.center;
  final accent = clayPalette(tone).accent;
  return [
    (x, border.top),
    (x, border.bottom - 1),
    (border.left, y),
    (border.right - 1, y),
  ].every((at) => photo.at(at.$1.round(), at.$2.round()) == accent);
}
