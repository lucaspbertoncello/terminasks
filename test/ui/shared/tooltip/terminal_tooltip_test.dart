import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/tooltip/quiet_tooltips.dart';
import 'package:terminasks/ui/shared/tooltip/terminal_tooltip.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/show_tooltip.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

const String _text = 'modo claro ou escuro (c)';
const Key _child = ValueKey('child');
const Rect _middle = Rect.fromLTWH(400, 200, 80, 24);
const Duration _wait = Duration(milliseconds: 600);

/// The box around the text.
final Finder _tip = find
    .ancestor(of: find.text(_text), matching: find.byType(Container))
    .first;

void main() {
  testWidgets('it shows 600 ms after the mouse stops, and goes at once', (
    tester,
  ) async {
    await _pumpTooltip(tester);
    final mouse = await addMouse(tester);

    await mouse.moveTo(_middle.center);
    await tester.pump(const Duration(milliseconds: 599));
    expect(find.text(_text), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text(_text), findsOneWidget);
    // It stays while the mouse does.
    await tester.pump(const Duration(seconds: 5));
    expect(find.text(_text), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump();
    expect(find.text(_text), findsNothing);
  });

  testWidgets('a mouse that only passes shows nothing', (tester) async {
    await _pumpTooltip(tester);
    final mouse = await addMouse(tester);

    await mouse.moveTo(_middle.center);
    await tester.pump(const Duration(milliseconds: 300));
    await mouse.moveTo(Offset.zero);
    await tester.pump(_wait);
    await tester.pump();

    expect(find.text(_text), findsNothing);
  });

  testWidgets('while the tooltips are quiet it is not seen', (tester) async {
    await _pumpTooltip(tester, isQuiet: true);
    await showTooltip(tester, _middle.center);
    expect(find.text(_text), findsNothing);

    await _pumpTooltip(tester);
    expect(find.text(_text), findsOneWidget);
  });

  testWidgets('a finger does not open it', (tester) async {
    await _pumpTooltip(tester);

    await tester.longPressAt(_middle.center);
    await tester.pump(_wait);

    expect(find.text(_text), findsNothing);
  });

  testWidgets('it is 6 px below, in the middle of what it is about', (
    tester,
  ) async {
    await _pumpTooltip(tester);
    await showTooltip(tester, _middle.center);

    final tip = tester.getRect(_tip);
    expect(tip.top, _middle.bottom + 6);
    expect(tip.center.dx, closeTo(_middle.center.dx, 0.5));
    expectWholePixels([tip], 1);
  });

  testWidgets('with no room below it is 6 px above', (tester) async {
    const low = Rect.fromLTWH(400, 570, 80, 24);
    await _pumpTooltip(tester, at: low);
    await showTooltip(tester, low.center);

    expect(tester.getRect(_tip).bottom, low.top - 6);
  });

  for (final (name, at, side) in const [
    ('left', Rect.fromLTWH(0, 200, 30, 24), 8.0),
    ('right', Rect.fromLTWH(970, 200, 30, 24), 992.0),
  ]) {
    testWidgets('it stays 8 px from the $name side of the window', (
      tester,
    ) async {
      await _pumpTooltip(tester, at: at);
      await showTooltip(tester, at.center);

      final tip = tester.getRect(_tip);
      expect(name == 'left' ? tip.left : tip.right, side);
    });
  }

  for (final tone in Tone.values) {
    testWidgets('it is small text in a box of bg1: ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await _pumpTooltip(tester, tone: tone);
      await showTooltip(tester, _middle.center);

      expect(groundOf(tester, _tip), colors.bg1);
      final style = styleOf(tester, _text);
      expect((style?.fontSize, style?.color), (13, colors.fg));
      // The border and one character at each side.
      expect(
        tester.getTopLeft(find.text(_text)).dx - tester.getRect(_tip).left,
        9,
      );
      final decoration =
          tester.widget<Container>(_tip).decoration! as BoxDecoration;
      expect(decoration.border, Border.all(color: colors.line2));
      expect(decoration.borderRadius, BorderRadius.circular(4));
    });
  }

  testWidgets('it does not hold the clicks of what is under it', (
    tester,
  ) async {
    var presses = 0;
    await _pumpTooltip(tester, onGround: () => presses++);
    await showTooltip(tester, _middle.center);

    await tester.tapAt(tester.getCenter(_tip), kind: PointerDeviceKind.mouse);

    expect(presses, 1);
  });

  testWidgets('the screen reader does not hear it', (tester) async {
    await _pumpTooltip(tester);
    await showTooltip(tester, _middle.center);

    expect(find.semantics.byLabel(_text), findsNothing);
    expect(tester.getSemantics(find.byKey(_child)).tooltip, isEmpty);
  });
}

Future<void> _pumpTooltip(
  WidgetTester tester, {
  Rect at = _middle,
  VoidCallback? onGround,
  Tone tone = Tone.dark,
  bool isQuiet = false,
}) {
  return pumpThemed(
    tester,
    Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onGround,
          ),
        ),
        Positioned.fromRect(
          rect: at,
          child: QuietTooltips(
            isQuiet: isQuiet,
            child: const TerminalTooltip(
              text: _text,
              child: ColoredBox(key: _child, color: Color(0xFF000000)),
            ),
          ),
        ),
      ],
    ),
    tone: tone,
    physicalSize: const Size(1000, 600),
  );
}
