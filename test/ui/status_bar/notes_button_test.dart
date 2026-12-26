import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/status_bar/notes_button.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/input/add_mouse.dart';
import '../../support/input/press_tab.dart';
import '../../support/input/show_tooltip.dart';
import '../../support/oracle/layout_expectations.dart';
import '../../support/pixels/ground_of.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_themed.dart';

final Finder _button = find.byKey(const ValueKey('notesButton'));
final Finder _name = find.byKey(const ValueKey('name'));
final Finder _mark = find.byKey(const ValueKey('mark'));

Future<void> _pumpButton(
  WidgetTester tester, {
  bool isOpen = false,
  bool hasNotes = true,
  VoidCallback? onPressed,
  Alignment at = Alignment.topLeft,
  Tone tone = Tone.dark,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: at,
      child: NotesButton(
        isOpen: isOpen,
        hasNotes: hasNotes,
        onPressed: onPressed ?? () {},
      ),
    ),
    tone: tone,
    pixelRatio: pixelRatio,
  );
}

void main() {
  testWidgets('is 24 px high, with a square of 5 after the name', (
    tester,
  ) async {
    await _pumpButton(tester);

    expect(tester.getRect(_button), const Rect.fromLTWH(0, 0, 62, 24));
    expect(tester.getRect(_name), const Rect.fromLTWH(6, 2, 39, 20));
    expect(tester.getRect(_mark), const Rect.fromLTWH(51, 9, 5, 5));
  });

  for (final tone in Tone.values) {
    testWidgets('the mark is of the accent, with corners of 1, in '
        '${tone.code}', (tester) async {
      await _pumpButton(tester, tone: tone);

      expect(
        _mark,
        paints..rrect(
          color: clayPalette(tone).accent,
          rrect: RRect.fromLTRBR(0, 0, 5, 5, const Radius.circular(1)),
        ),
      );
    });
  }

  testWidgets('without a note there is no mark', (tester) async {
    await _pumpButton(tester, hasNotes: false);

    expect(_mark, findsNothing);
    expect(tester.getSize(_button), const Size(51, 24));
  });

  testWidgets('at rest it has no ground, and lights up in 140 ms', (
    tester,
  ) async {
    final colors = clayPalette(Tone.dark);
    await _pumpButton(tester);
    expect(groundOf(tester, _button), isNull);
    expect(styleOf(tester, 'notas')?.color, colors.fg2);

    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(_button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(groundOf(tester, _button), isNot(colors.bg3));
    expect(
      styleOf(tester, 'notas')?.color,
      isNot(anyOf(colors.fg2, colors.fg)),
    );
    // Just before the end: a shorter time would have arrived by now.
    await tester.pump(const Duration(milliseconds: 60));
    expect(groundOf(tester, _button), isNot(colors.bg3));
    expect(styleOf(tester, 'notas')?.color, isNot(colors.fg));
    await tester.pump(const Duration(milliseconds: 10));

    expect(groundOf(tester, _button), colors.bg3);
    expect(styleOf(tester, 'notas')?.color, colors.fg);
  });

  testWidgets('stays lit while the panel is open, with corners of 3', (
    tester,
  ) async {
    final colors = clayPalette(Tone.dark);
    await _pumpButton(tester, isOpen: true);

    expect(styleOf(tester, 'notas')?.color, colors.fg);
    expect(
      _button,
      paints..rrect(
        color: colors.bg3,
        rrect: RRect.fromLTRBR(0, 0, 62, 24, const Radius.circular(3)),
      ),
    );
  });

  testWidgets('a click and Enter press it', (tester) async {
    var presses = 0;
    await _pumpButton(tester, onPressed: () => presses++);

    await tester.tap(_button, kind: PointerDeviceKind.mouse);
    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 2);
  });

  for (final isOpen in [false, true]) {
    testWidgets('says its name, and that the panel is '
        '${isOpen ? 'open' : 'shut'}', (tester) async {
      await _pumpButton(tester, isOpen: isOpen);

      expect(
        tester.getSemantics(_button),
        isSemantics(label: 'notas', hasToggledState: true, isToggled: isOpen),
      );
    });
  }

  testWidgets('its tooltip tells the key', (tester) async {
    await _pumpButton(tester, at: Alignment.bottomRight);

    await showTooltip(tester, tester.getCenter(_button));

    expect(find.text('notas (b)'), findsOneWidget);
  });

  testWidgets('its boxes fill whole pixels at 1.25', (tester) async {
    await _pumpButton(tester, pixelRatio: 1.25);

    expectWholePixels([
      for (final part in [_button, _name, _mark]) tester.getRect(part),
    ], 1.25);
  });
}
