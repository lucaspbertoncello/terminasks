import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/tone/tone_button.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../../support/fakes/fake_settings_repository.dart';
import '../../support/input/add_mouse.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_bar_part.dart';

final Finder _button = find.byKey(const ValueKey('toneButton'));
final Finder _name = find.byKey(const ValueKey('toneName'));

const Widget _corner = Align(alignment: Alignment.topLeft, child: ToneButton());

void main() {
  for (final tone in Tone.values) {
    testWidgets('names the tone and is a toggle, on in the light: '
        '${tone.code}', (tester) async {
      await pumpBarPart(tester, _corner, tone: tone);

      expect(find.text(tone.label), findsOneWidget);
      expect(
        tester.getSemantics(_button),
        isSemantics(
          label: 'modo claro ou escuro',
          hasToggledState: true,
          isToggled: tone == Tone.light,
          isButton: false,
        ),
      );
    });
  }

  testWidgets('a click changes the tone and saves it', (tester) async {
    final settings = FakeSettingsRepository();
    final container = await pumpBarPart(tester, _corner, settings: settings);

    await tester.tap(_button, kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(container.read(toneProvider), Tone.light);
    expect(find.text('claro'), findsOneWidget);
    expect(settings.written, [(SettingKey.mode, 'light')]);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Tab and Enter change the tone', (tester) async {
    final container = await pumpBarPart(tester, _corner);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(container.read(toneProvider), Tone.light);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('is 24 px high, and the box of the name follows its width', (
    tester,
  ) async {
    await pumpBarPart(tester, _corner);

    expect(tester.getRect(_button), const Rect.fromLTWH(0, 0, 97, 24));
    expect(tester.getRect(_name), const Rect.fromLTWH(44, 2, 47, 20));
    await tester.tap(_button, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(tester.getRect(_button), const Rect.fromLTWH(0, 0, 89, 24));
    expect(tester.getRect(_name), const Rect.fromLTWH(44, 2, 39, 20));
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('its ground has corners of 3', (tester) async {
    await pumpBarPart(tester, _corner);
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(_button));
    await tester.pumpAndSettle();

    expect(
      _button,
      paints..rrect(
        color: clayPalette(Tone.dark).bg3,
        rrect: RRect.fromLTRBR(0, 0, 97, 24, const Radius.circular(3)),
      ),
    );
  });

  testWidgets('the name is never wrapped nor cut', (tester) async {
    await pumpBarPart(tester, _corner);

    final paragraph = tester.renderObject<RenderParagraph>(find.text('escuro'));
    expect(paragraph.softWrap, isFalse);
    expect(paragraph.overflow, TextOverflow.visible);
    expect(paragraph.didExceedMaxLines, isFalse);
  });

  for (final tone in Tone.values) {
    testWidgets('lights up under the mouse, in ${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpBarPart(tester, _corner, tone: tone);
      final mouse = await addMouse(tester);
      await mouse.moveTo(const Offset(960, 540));
      await tester.pumpAndSettle();
      expect(groundOf(tester, _button), isNull);
      expect(styleOf(tester, tone.label)?.color, colors.fg2);

      await mouse.moveTo(tester.getCenter(_button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
      expect(groundOf(tester, _button), isNot(colors.bg3));
      expect(
        styleOf(tester, tone.label)?.color,
        isNot(anyOf(colors.fg2, colors.fg)),
      );
      await tester.pump(const Duration(milliseconds: 70));

      expect(groundOf(tester, _button), colors.bg3);
      expect(styleOf(tester, tone.label)?.color, colors.fg);
    });
  }

  testWidgets('its tooltip tells the key, above it at the foot of the window', (
    tester,
  ) async {
    await pumpBarPart(
      tester,
      const Align(alignment: Alignment.bottomRight, child: ToneButton()),
    );
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(_button));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    final tip = find.ancestor(
      of: find.text('modo claro ou escuro (c)'),
      matching: find.byType(Container),
    );
    expect(tester.getRect(tip.first).bottom, tester.getRect(_button).top - 6);
    expect(tester.getRect(tip.first).right, 1920 - 8);
  });

  testWidgets('its boxes fill whole pixels at 1.25', (tester) async {
    await pumpBarPart(tester, _corner, pixelRatio: 1.25);

    expectWholePixels([tester.getRect(_button), tester.getRect(_name)], 1.25);
  });
}
