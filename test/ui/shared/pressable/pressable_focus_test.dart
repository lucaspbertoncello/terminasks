import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_pressables.dart';

void main() {
  testWidgets('Enter and Space press the one that has the focus', (
    tester,
  ) async {
    var presses = 0;
    await pumpPressables(tester, [testPressable(onPressed: () => presses++)]);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 0);

    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 2);
  });

  testWidgets('by default only Tab brings the focus, with corners of 3', (
    tester,
  ) async {
    var presses = 0;
    // Built here: testPressable gives a value to everything that has a default.
    await pumpPressables(tester, [
      Pressable(
        onPressed: () => presses++,
        semanticLabel: 'modo',
        builder: (_, _) => SizedBox.fromSize(size: testPressableSize),
      ),
    ]);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 0);

    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 1);
    expect(
      firstPressable,
      _paintsRing(Tone.dark, gap: 2, width: 1, cornerRadius: 3),
    );
  });

  testWidgets('one with the initial focus is pressed with no Tab or click', (
    tester,
  ) async {
    var presses = 0;
    await pumpPressables(tester, [
      testPressable(),
      testPressable(hasInitialFocus: true, onPressed: () => presses++),
    ]);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(presses, 1);
  });

  testWidgets('Tab skips one that is not focusable, which still clicks', (
    tester,
  ) async {
    final pressed = <String>[];
    await pumpPressables(tester, [
      testPressable(isFocusable: false, onPressed: () => pressed.add('first')),
      testPressable(onPressed: () => pressed.add('second')),
    ]);

    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.tap(firstPressable, kind: PointerDeviceKind.mouse);

    expect(pressed, ['second', 'first']);
  });

  testWidgets('a disabled one never takes the focus', (tester) async {
    var presses = 0;
    await pumpPressables(tester, [
      testPressable(onPressed: null, hasInitialFocus: true),
      testPressable(onPressed: () => presses++),
    ]);

    // The first Tab would leave it and the second come back to it.
    for (var tabs = 1; tabs <= 2; tabs++) {
      await pressTab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);

      expect(presses, tabs);
    }
  });

  testWidgets('Tab draws a ring around it and keeps its size', (tester) async {
    await pumpPressables(tester, [testPressable()]);
    expect(firstPressable, isNot(paints..drrect()));
    final before = tester.getRect(firstPressable);

    await pressTab(tester);

    expect(firstPressable, _paintsRing(Tone.dark, gap: 2, width: 1));
    expect(tester.getRect(firstPressable), before);
  });

  testWidgets('the ring follows the scale, the tone and the corner', (
    tester,
  ) async {
    await pumpPressables(
      tester,
      [testPressable(cornerRadius: 6)],
      tone: Tone.light,
      pixelRatio: 1.25,
    );

    await pressTab(tester);

    // Two physical pixels of gap and one of ring.
    expect(
      firstPressable,
      _paintsRing(Tone.light, gap: 1.6, width: 0.8, cornerRadius: 6),
    );
  });

  testWidgets('a mouse click gives neither focus nor ring', (tester) async {
    var presses = 0;
    await pumpPressables(tester, [testPressable(onPressed: () => presses++)]);

    await tester.tap(firstPressable, kind: PointerDeviceKind.mouse);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(presses, 1);
    expect(firstPressable, isNot(paints..drrect()));
  });

  testWidgets('the ring goes away when it is disabled', (tester) async {
    await pumpPressables(tester, [testPressable()]);
    await pressTab(tester);

    await pumpPressables(tester, [testPressable(onPressed: null)]);
    await tester.pump();

    expect(firstPressable, isNot(paints..drrect()));
  });
}

/// Paints the ring of the accent of [tone], [width] thick, [gap] away from a
/// [testPressable] with corners of [cornerRadius].
PaintPattern _paintsRing(
  Tone tone, {
  required double gap,
  required double width,
  double cornerRadius = 3,
}) {
  final inner = RRect.fromRectAndRadius(
    (Offset.zero & testPressableSize).inflate(gap),
    Radius.circular(cornerRadius + gap),
  );
  return paints..drrect(
    outer: inner.inflate(width),
    inner: inner,
    color: clayPalette(tone).accent,
  );
}
