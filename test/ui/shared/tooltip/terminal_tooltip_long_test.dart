import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';

import '../../../support/input/show_tooltip.dart';
import '../../../support/pump/pump_themed.dart';

/// An address of 400 letters, with nowhere to break it.
final String _long = 'https://${'a' * 392}';

const Size _window = Size(980, 640);

void main() {
  for (final (side, at) in const [
    ('below', Rect.fromLTWH(400, 100, 80, 24)),
    ('above', Rect.fromLTWH(400, 600, 80, 24)),
  ]) {
    testWidgets('a text wider than the window goes on in more lines, all of it '
        'in the window, $side of what it is about', (tester) async {
      await pumpThemed(
        tester,
        Stack(
          children: [
            Positioned.fromRect(
              rect: at,
              child: TerminalTooltip(
                text: _long,
                child: const ColoredBox(color: Color(0xFF000000)),
              ),
            ),
          ],
        ),
        physicalSize: _window,
      );

      await showTooltip(tester, at.center);

      final text = find.text(_long);
      final tip = tester.getRect(
        find.ancestor(of: text, matching: find.byType(Container)).first,
      );
      expect((tip.left, tip.right), (8.0, 972.0));
      if (side == 'below') {
        expect(tip.top, at.bottom + 6);
      } else {
        expect(tip.bottom, at.top - 6);
      }
      final paragraph = tester.renderObject<RenderParagraph>(text);
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: _long.length),
      );
      expect({for (final box in boxes) box.top}.length, greaterThan(1));
      for (final box in boxes) {
        final place = box.toRect().shift(paragraph.localToGlobal(Offset.zero));
        expect(place.left, greaterThanOrEqualTo(tip.left));
        expect(place.right, lessThanOrEqualTo(tip.right));
        expect(place.bottom, lessThanOrEqualTo(tip.bottom));
      }
    });
  }
}
