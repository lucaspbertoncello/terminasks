import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/input/show_tooltip.dart';
import '../../../../support/pixels/compare_colors.dart';
import '../../../../support/pump/pump_category_colors.dart';

const List<String> _names = [
  'azul',
  'ciano',
  'verde',
  'amarelo',
  'laranja',
  'vermelho',
  'violeta',
  'rosa',
];

/// What is 2, 3 and 4 px to the left of the color at [index]: the ring of
/// today goes from 2 to 3.5 px.
Future<List<String>> _ringAt(WidgetTester tester, int index) async {
  return [
    for (final away in [2, 3, 4])
      colorCode(await leftOfColor(tester, index, away)),
  ];
}

void main() {
  final colors = clayPalette(Tone.dark);

  testWidgets('a click chooses a color, and on the chosen one asks nothing', (
    tester,
  ) async {
    final log = await pumpHealthColors(tester);

    await chooseColor(tester, 5);
    await chooseColor(tester, 2);

    expect(log, ['recolor h red']);
  });

  for (final tone in Tone.values) {
    testWidgets('the chosen one has a ring of 1.5 px in the color of the text, '
        'also under the mouse, and another one a faint ring while the mouse is '
        'on it, in ${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      final none = List.filled(3, colorCode(colors.bg1));
      // The fourth pixel is half covered.
      List<Matcher> ringOf(Color ink) => [
        equals(colorCode(colors.bg1)),
        equals(colorCode(ink)),
        _closeTo(Color.lerp(colors.bg1, ink, 0.5)!),
      ];
      await pumpHealthColors(tester, tone: tone);
      final mouse = await addMouse(tester);
      // After a click, the hover of a radio button goes quiet on its own.
      await mouse.down(Offset.zero);
      await mouse.up();
      await tester.pump();
      final chosen = await _ringAt(tester, 2);
      final resting = await _ringAt(tester, 5);

      await mouse.moveTo(tester.getCenter(healthColor(5)));
      await tester.pumpAndSettle();
      final hovered = await _ringAt(tester, 5);
      await mouse.moveTo(tester.getCenter(healthColor(2)));
      await tester.pumpAndSettle();

      expect(chosen, ringOf(colors.fg));
      expect(resting, none);
      expect(hovered, ringOf(colors.line2));
      expect(await _ringAt(tester, 5), none);
      expect(await _ringAt(tester, 2), ringOf(colors.fg));
    });
  }

  testWidgets('the ring under the mouse takes 140 ms to show', (tester) async {
    await pumpHealthColors(tester);
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(healthColor(5)));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 70));
    final half = await leftOfColor(tester, 5, 3);
    // Near the end the curve is flat, and the pixel already has its color.
    await tester.pump(const Duration(milliseconds: 60));
    final isStillMoving = tester.hasRunningAnimations;
    // An animation ends on the first frame after its time.
    await tester.pump(const Duration(milliseconds: 11));

    expect(half, isNot(anyOf(colors.bg1, colors.line2)));
    expect((isStillMoving, tester.hasRunningAnimations), (true, false));
    expect(await leftOfColor(tester, 5, 3), colors.line2);
  });

  testWidgets('the mouse on a color is a hand, and there it says its name', (
    tester,
  ) async {
    await pumpHealthColors(tester);

    await showTooltip(tester, tester.getCenter(healthColor(1)));

    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
    expect(find.text('ciano'), findsOne);
  });

  testWidgets('the screen reader finds the colors of the category, each one by '
      'its own name and none as a button', (tester) async {
    await pumpHealthColors(tester);

    expect(find.bySemanticsLabel('Cor de Saúde'), findsOne);
    for (final (index, name) in _names.indexed) {
      final radio = find.descendant(
        of: healthColor(index),
        matching: find.byType(RawRadio<CategoryColor>),
      );
      expect(
        tester.getSemantics(radio),
        isSemantics(
          label: name,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: index == 2,
          isButton: false,
        ),
      );
    }
  });
}

/// A color code that is at most 2 of 255 away from [color] in each channel.
Matcher _closeTo(Color color) {
  return predicate<String>((code) {
    final read = Color(0xFF000000 | int.parse(code.substring(1), radix: 16));
    return isCloseColor(read, color, 2);
  }, 'close to ${colorCode(color)}');
}
