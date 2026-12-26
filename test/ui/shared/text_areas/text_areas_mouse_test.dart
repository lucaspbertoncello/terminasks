import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/text_areas/text_area.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/pump/pump_text_areas.dart';

// `aaaa bbbb ` and `cccc dddd`: from the first b to the last c, an area has a
// piece at the end of the first line and one at the start of the second.
const _text = [TextSpan(text: 'aaaa bbbb cccc dddd')];
const Offset _onFirst = Offset(60, 10);
const Offset _onSecond = Offset(10, 35);

const Map<String, Offset> _outside = {
  'before the first piece': Offset(20, 10),
  'between the two lines': Offset(20, 23.5),
  'after the second piece': Offset(60, 35),
};

void main() {
  testWidgets('the mouse finds an area on each of its pieces', (tester) async {
    var presses = 0;
    await pumpTextAreas(
      tester,
      _text,
      areas: [pressedArea(5, 14, onPressed: () => presses++)],
    );

    await tester.tapAt(_onFirst, kind: PointerDeviceKind.mouse);
    await tester.tapAt(_onSecond, kind: PointerDeviceKind.mouse);

    expect(presses, 2);
  });

  for (final MapEntry(key: name, value: at) in _outside.entries) {
    testWidgets('the mouse does not find an area $name', (tester) async {
      var presses = 0;
      final lit = <String>{};
      await pumpTextAreas(
        tester,
        _text,
        areas: [pressedArea(5, 14, onPressed: () => presses++, lit: lit)],
      );
      final mouse = await addMouse(tester);
      await mouse.moveTo(_onFirst);
      await tester.pump();
      expect(lit, {'area'});

      await mouse.moveTo(at);
      await tester.pump();
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);

      expect(lit, isEmpty);
      expect(presses, 0);
    });

    testWidgets(
      'what is pressed on an area and released $name does not count',
      (tester) async {
        var presses = 0;
        await pumpTextAreas(
          tester,
          _text,
          areas: [pressedArea(5, 14, onPressed: () => presses++)],
        );

        final mouse = await tester.startGesture(
          _onFirst,
          kind: PointerDeviceKind.mouse,
        );
        await mouse.moveTo(at);
        await mouse.up();

        expect(presses, 0);
      },
    );
  }

  testWidgets('what is pressed on a piece and released on the other counts', (
    tester,
  ) async {
    var presses = 0;
    await pumpTextAreas(
      tester,
      _text,
      areas: [pressedArea(5, 14, onPressed: () => presses++)],
    );

    final mouse = await tester.startGesture(
      _onFirst,
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(_onSecond);
    await mouse.up();

    expect(presses, 1);
  });

  testWidgets('of two areas one over the other both light up, and the click '
      'and the cursor are of the last', (tester) async {
    final pressed = <String>[];
    final lit = <String>{};
    await pumpTextAreas(
      tester,
      _text,
      areas: [
        _withCursor(
          pressedArea(
            0,
            19,
            name: 'under',
            lit: lit,
            onPressed: () => pressed.add('under'),
          ),
          SystemMouseCursors.help,
        ),
        _withCursor(
          pressedArea(
            5,
            9,
            name: 'over',
            lit: lit,
            onPressed: () => pressed.add('over'),
          ),
          SystemMouseCursors.grab,
        ),
      ],
    );
    final mouse = await addMouse(tester);

    await mouse.moveTo(_onFirst);
    await tester.pump();
    expect(lit, {'under', 'over'});
    expect(cursorOfMouse(), SystemMouseCursors.grab);

    await tester.tapAt(_onFirst, kind: PointerDeviceKind.mouse);
    expect(pressed, ['over']);
  });
}

/// [area], over which the mouse is [cursor].
TextArea _withCursor(TextArea area, MouseCursor cursor) {
  return TextArea(
    start: area.start,
    end: area.end,
    builder: (context, pieces) => Stack(
      fit: StackFit.expand,
      children: [
        area.builder(context, pieces),
        MouseRegion(
          cursor: cursor,
          opaque: false,
          hitTestBehavior: HitTestBehavior.translucent,
        ),
      ],
    ),
  );
}
