import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/version/app_version.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/version/new_version_button.dart';

import '../../support/input/add_mouse.dart';
import '../../support/input/press_tab.dart';
import '../../support/look/pump_and_compare.dart';
import '../../support/look/today_look.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_themed.dart';

final Finder _button = find.byKey(const ValueKey('newVersion'));
final Finder _name = find.byKey(const ValueKey('versionName'));
final Finder _arrow = find.byKey(const ValueKey('versionArrow'));

Future<void> _pumpButton(
  WidgetTester tester, {
  VoidCallback? onPressed,
  double pixelRatio = 1,
  Tone tone = Tone.dark,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: NewVersionButton(
        version: const AppVersion(1, 1, 0),
        onPressed: onPressed ?? () {},
      ),
    ),
    pixelRatio: pixelRatio,
    tone: tone,
  );
}

void main() {
  final colors = clayPalette(Tone.dark);

  for (final tone in Tone.values) {
    testWidgets('is as drawn, in ${tone.code}', (tester) async {
      final differences = await pumpAndCompare(
        tester,
        TodayLook.read('newVersion', file: 'backup_look.json'),
        NewVersionButton(version: const AppVersion(1, 1, 0), onPressed: () {}),
        at: 'newVersion',
        covers: {'newVersion'},
        tone: tone,
      );

      expect(differences, isEmpty);
    });
  }

  testWidgets('is 24 px high, with the arrow in a place of 9,5', (
    tester,
  ) async {
    await _pumpButton(tester);

    expect(tester.getRect(_button), const Rect.fromLTWH(0, 0, 124, 24));
    expect(tester.getRect(_name), const Rect.fromLTWH(6, 2, 94, 20));
    expect(tester.getRect(_arrow), const Rect.fromLTWH(108, 2, 10, 20));
  });

  testWidgets('under the mouse its ground lights up in 140 ms, and the text '
      'stays in the accent', (tester) async {
    await _pumpButton(tester);
    expect(groundOf(tester, _button), isNull);
    expect(styleOf(tester, 'versão 1.1.0')?.color, colors.accent);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(_button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(groundOf(tester, _button), isNot(colors.bg3));
    expect(styleOf(tester, 'versão 1.1.0')?.color, colors.accent);
    // Just before the end: a shorter time would have arrived by now.
    await tester.pump(const Duration(milliseconds: 60));
    expect(groundOf(tester, _button), isNot(colors.bg3));
    await tester.pump(const Duration(milliseconds: 10));

    expect(groundOf(tester, _button), colors.bg3);
    expect(styleOf(tester, 'versão 1.1.0')?.color, colors.accent);
    expect(styleOf(tester, '↗')?.color, colors.accent);
    expect(
      _button,
      paints..rrect(
        color: colors.bg3,
        rrect: RRect.fromLTRBR(0, 0, 124, 24, const Radius.circular(3)),
      ),
    );
  });

  testWidgets('when the tone changes, the arrow changes with the name', (
    tester,
  ) async {
    final light = clayPalette(Tone.light).accent;
    await _pumpButton(tester);

    await _pumpButton(tester, tone: Tone.light);
    await tester.pump(const Duration(milliseconds: 70));
    final onTheWay = styleOf(tester, 'versão 1.1.0')?.color;
    expect(onTheWay, isNot(anyOf(colors.accent, light)));
    expect(styleOf(tester, '↗')?.color, onTheWay);

    await tester.pumpAndSettle();
    expect(styleOf(tester, '↗')?.color, light);
  });

  testWidgets('a click and Enter press it', (tester) async {
    var presses = 0;
    await _pumpButton(tester, onPressed: () => presses++);

    await tester.tap(_button, kind: PointerDeviceKind.mouse);
    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 2);
  });

  testWidgets('tells the screen reader what it does', (tester) async {
    await _pumpButton(tester);

    expect(
      tester.getSemantics(_button),
      isSemantics(label: 'baixar a versão 1.1.0', isButton: true),
    );
  });

  testWidgets('its boxes fill whole pixels at 1.25', (tester) async {
    await _pumpButton(tester, pixelRatio: 1.25);

    expectWholePixels([
      for (final part in [_button, _name, _arrow]) tester.getRect(part),
    ], 1.25);
  });
}
