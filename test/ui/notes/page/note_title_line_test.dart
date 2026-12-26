import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_page.dart';

const Duration _time = Duration(milliseconds: 140);
const Duration _last = Duration(milliseconds: 10);

/// The color of the line under the title.
Color? _line(WidgetTester tester) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.ancestor(of: noteTitle, matching: find.byType(DecoratedBox)),
  );
  final decoration = boxes.first.decoration as BoxDecoration;
  return (decoration.border as Border?)?.bottom.color;
}

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    testWidgets('the line comes in 140 ms, under the mouse and with the focus, '
        'in ${tone.code}', (tester) async {
      await pumpNotePage(tester, notePageOf(), tone: tone);
      expect(_line(tester)?.a, 0);
      final mouse = await addMouse(tester);

      await mouse.moveTo(tester.getCenter(noteTitle));
      await tester.pump();
      await tester.pump(_time * 0.5);
      expect(_line(tester)?.a, inExclusiveRange(0, 1));
      await tester.pump(_time * 0.5 - _last);
      expect(_line(tester), isNot(colors.line2));
      await tester.pump(_last);
      expect(_line(tester), colors.line2);

      tester.widget<EditableText>(noteTitle).focusNode.requestFocus();
      await tester.pump();
      await tester.pump(_time);
      expect(_line(tester), colors.accent);

      // The focus is worth more than the mouse.
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_line(tester), colors.accent);
    }, variant: onWindows);
  }
}
