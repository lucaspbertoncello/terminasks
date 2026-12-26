import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/panel/dark_ground.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pump/pump_layers.dart';
import '../../../support/pump/pump_themed.dart';
import '../../../support/semantics/expect_nothing_for_screen_reader.dart';

// The bar at the top, with the line under it.
const double _bar = 41;

/// Shows the ground over something that fills the window. Gives who was clicked,
/// in order.
Future<List<String>> _pump(WidgetTester tester) async {
  final clicked = <String>[];
  await pumpThemed(
    tester,
    Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: () => clicked.add('behind'),
        ),
        DarkGround(
          fades: false,
          isLeaving: false,
          onPressed: () => clicked.add('ground'),
        ),
      ],
    ),
  );
  return clicked;
}

void main() {
  testWidgets('it darkens the whole window, at once when it does not fade', (
    tester,
  ) async {
    await _pump(tester);

    expect(tester.getRect(backdrop), const Rect.fromLTRB(0, 0, 1920, 1080));
    expect(
      tester.widget<ColoredBox>(backdrop).color,
      clayPalette(Tone.dark).scrim,
    );
  });

  testWidgets('a click on it is its own, and one on the bar at the top goes '
      'through', (tester) async {
    final clicked = await _pump(tester);

    for (final (y, who) in [
      (0.0, 'behind'),
      (_bar - 1, 'behind'),
      (_bar, 'ground'),
      (1079.0, 'ground'),
    ]) {
      clicked.clear();
      await tester.tapAt(Offset(960, y), kind: PointerDeviceKind.mouse);
      expect(clicked, [who], reason: 'at $y');
    }
  });

  testWidgets('the screen reader does not find it', (tester) async {
    await _pump(tester);

    expectNothingForScreenReader();
  });
}
