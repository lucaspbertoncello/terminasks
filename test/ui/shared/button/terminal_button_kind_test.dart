import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/button/terminal_button.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_themed.dart';

final Finder _button = find.byType(TerminalButton);

Widget _corner(
  TerminalButtonKind kind, {
  bool isSmall = false,
  FocusNode? focusNode,
  VoidCallback onPressed = _ignore,
}) {
  return Align(
    alignment: Alignment.topLeft,
    child: TerminalButton(
      label: 'excluir',
      kind: kind,
      isSmall: isSmall,
      focusNode: focusNode,
      onPressed: onPressed,
    ),
  );
}

Color? _borderColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _button, matching: find.byType(DecoratedBox)),
  );
  return (box.decoration as BoxDecoration).border?.top.color;
}

void _ignore() {}

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    testWidgets('quiet has no border and grey letters at rest, and turns red '
        'under the mouse, in ${tone.code}', (tester) async {
      await pumpThemed(tester, _corner(TerminalButtonKind.quiet), tone: tone);
      expect(groundOf(tester, _button), isNull);
      expect(_borderColor(tester)?.a, 0);
      expect(styleOf(tester, 'excluir')?.color, colors.fg3);

      await (await addMouse(tester)).moveTo(tester.getCenter(_button));
      await tester.pumpAndSettle();

      expect(groundOf(tester, _button), colors.bg3);
      expect(_borderColor(tester)?.a, 0);
      expect(styleOf(tester, 'excluir')?.color, colors.red);
    });

    testWidgets('quiet turns red with the focus of the keyboard too, in '
        '${tone.code}', (tester) async {
      await pumpThemed(tester, _corner(TerminalButtonKind.quiet), tone: tone);

      await pressTab(tester);
      await tester.pumpAndSettle();

      expect(groundOf(tester, _button), colors.bg3);
      expect(styleOf(tester, 'excluir')?.color, colors.red);
    });

    testWidgets('danger is red with letters that are seen, also under the '
        'mouse, in ${tone.code}', (tester) async {
      await pumpThemed(tester, _corner(TerminalButtonKind.danger), tone: tone);
      for (final isUnder in [false, true]) {
        if (isUnder) {
          await (await addMouse(tester)).moveTo(tester.getCenter(_button));
          await tester.pumpAndSettle();
        }

        expect(groundOf(tester, _button), colors.red);
        expect(_borderColor(tester), colors.red);
        expect(styleOf(tester, 'excluir')?.color, colors.onAccent);
      }
    });
  }

  testWidgets('a small one writes in 13 px, with 1.2 of those characters at '
      'each side', (tester) async {
    await pumpThemed(tester, _corner(TerminalButtonKind.plain, isSmall: true));

    // Seven characters of 7.8 take 55, with two sides of 9 and two borders.
    expect(tester.getRect(_button), const Rect.fromLTWH(0, 0, 75, 30));
    expect(styleOf(tester, 'excluir')?.fontSize, 13);
    // The line of 20 is in the middle of the 30.
    expect(tester.getTopLeft(find.text('excluir')), const Offset(10, 5));
  });

  testWidgets('who uses it can give it the focus', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    var presses = 0;
    await pumpThemed(
      tester,
      _corner(
        TerminalButtonKind.plain,
        focusNode: focusNode,
        onPressed: () => presses++,
      ),
    );

    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 1);
  });
}
