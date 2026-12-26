import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_choice_list.dart';

const List<String> _names = ['raiz', 'casa/', 'arquivo/'];

/// The style of the mark of the line [index].
TextStyle? _markOf(WidgetTester tester, int index) {
  final mark = find.descendant(
    of: find.descendant(
      of: choiceAt(index),
      matching: find.byKey(const ValueKey('box')),
    ),
    matching: find.byType(RichText),
  );
  return tester.widget<RichText>(mark).text.style;
}

/// The row of the screen on which the letters of [text] stand.
int _rowOf(WidgetTester tester, Finder text) {
  final box = tester.renderObject<RenderBox>(text);
  final down = box.getDryBaseline(box.constraints, TextBaseline.alphabetic);
  return (box.localToGlobal(Offset.zero).dy + (down ?? 0)).round();
}

void main() {
  testWidgets('the mark has a line of 24, and stands on the row of the name', (
    tester,
  ) async {
    await pumpChoiceList(tester, choiceList(_names, chosen: 1));

    final mark = find.text('(•)');
    expect(tester.getSize(mark).height, 24);
    expect(tester.getTopLeft(mark).dy, tester.getTopLeft(choiceAt(1)).dy + 2);
    expect(_rowOf(tester, mark), _rowOf(tester, find.text('casa/')));
  });

  for (final tone in Tone.values) {
    testWidgets('the chosen one has the mark in the accent, in ${tone.code}', (
      tester,
    ) async {
      final colors = clayPalette(tone);
      await pumpChoicesInPopover(
        tester,
        choiceList(_names, chosen: 1),
        tone: tone,
      );

      expect(find.text('(•)'), findsOneWidget);
      expect(find.text('( )'), findsNWidgets(2));
      expect(_markOf(tester, 1)?.color, colors.accent);
      expect(_markOf(tester, 0)?.color, colors.fg3);
      expect(styleOf(tester, 'casa/')?.color, colors.fg);
      expect(styleOf(tester, 'raiz')?.color, colors.fg2);
      expect(styleOf(tester, 'raiz')?.fontSize, 13);
      // Opened by the mouse: the focus does not show.
      expect(groundOf(tester, choiceAt(1)), isNull);
    });

    testWidgets('the mouse and the keyboard light a line at once, in '
        '${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpChoiceList(tester, choiceList(_names, chosen: 1), tone: tone);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(groundOf(tester, choiceAt(2)), colors.bg3);
      expect(styleOf(tester, 'arquivo/')?.color, colors.fg);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(groundOf(tester, choiceAt(2)), isNull);
      expect(styleOf(tester, 'arquivo/')?.color, colors.fg2);

      final mouse = await addMouse(tester);
      await mouse.moveTo(tester.getCenter(choiceAt(2)));
      await tester.pump();
      expect(groundOf(tester, choiceAt(2)), colors.bg3);
      expect(styleOf(tester, 'arquivo/')?.color, colors.fg);
    });
  }
}
