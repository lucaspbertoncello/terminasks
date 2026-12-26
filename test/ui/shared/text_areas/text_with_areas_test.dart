import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_text_areas.dart';

// Ten letters fit in the room: `aaaa bbbb ` and `cccc dddd`.
const _text = [TextSpan(text: 'aaaa bbbb cccc dddd')];

typedef _Seen = List<ValueListenable<List<Rect>>>;

void main() {
  testWidgets('an area that goes through two lines has a piece on each one, as '
      'high as the letters', (tester) async {
    final _Seen seen = [];
    await pumpTextAreas(tester, _text, areas: [pressedArea(5, 14, seen: seen)]);

    expect(seen.last.value, const [
      Rect.fromLTRB(45, 2, 90, 21),
      Rect.fromLTRB(0, 26, 36, 45),
    ]);
  });

  testWidgets('an area may reach further than its letters, and take the whole '
      'height of the line', (tester) async {
    final _Seen near = [];
    final _Seen whole = [];
    await pumpTextAreas(
      tester,
      _text,
      areas: [
        pressedArea(
          10,
          14,
          seen: near,
          reach: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        ),
        pressedArea(15, 19, seen: whole, takesLine: true),
      ],
    );

    expect(near.last.value, const [Rect.fromLTRB(-4, 25, 40, 46)]);
    expect(whole.last.value, const [Rect.fromLTRB(45, 24, 81, 48)]);
  });

  testWidgets('an area is told apart by the units of the text, with an emoji '
      'before it', (tester) async {
    final _Seen seen = [];
    await pumpTextAreas(
      tester,
      const [TextSpan(text: '😀 bb')],
      areas: [
        pressedArea(0, 2, seen: seen),
        pressedArea(3, 5, seen: seen),
      ],
    );

    final [emoji, letters] = [for (final it in seen) it.value.single];
    expect(letters.left, moreOrLessEquals(emoji.right + 9, epsilon: 1));
    expect(letters.width, 18);
  });

  testWidgets('the letters are over the ground of an area', (tester) async {
    await pumpTextAreas(
      tester,
      const [TextSpan(text: 'HH')],
      areas: [pressedArea(0, 2)],
    );
    final mouse = await addMouse(tester);
    await mouse.moveTo(const Offset(9, 10));
    await tester.pump();

    final photo = await capturePixels(tester);
    expect(photo.at(0, 3), litArea);
    expect([
      for (var x = 0; x < 9; x++) photo.at(x, 12),
    ], contains(predicate<Color>((color) => color.r < 0.2)));
  });

  testWidgets('it has the size of the paragraph, also when it is asked how '
      'high it is before it is drawn', (tester) async {
    await pumpTextAreas(tester, _text, areas: [pressedArea(5, 14)]);
    expect(tester.getSize(textWithAreas), const Size(90, 48));

    final box = tester.renderObject<RenderBox>(textWithAreas);
    expect(box.getMaxIntrinsicHeight(400), 24);
    expect(box.getMinIntrinsicHeight(36), 96);
    expect(box.getDryLayout(const BoxConstraints(maxWidth: 90)).height, 48);
    expect(
      box.getMaxIntrinsicWidth(double.infinity),
      moreOrLessEquals(171, epsilon: 0.01),
    );
  });

  testWidgets('the room on its sides is of the box, and not of the letters', (
    tester,
  ) async {
    final _Seen seen = [];
    await pumpTextAreas(
      tester,
      _text,
      areas: [pressedArea(5, 14, seen: seen)],
      width: 126,
      sides: 18,
    );

    expect(seen.last.value, const [
      Rect.fromLTRB(63, 2, 108, 21),
      Rect.fromLTRB(18, 26, 54, 45),
    ]);
    final box = tester.renderObject<RenderBox>(textWithAreas);
    expect(box.size, const Size(126, 48));
    expect(box.getMaxIntrinsicHeight(126), 48);
    expect(box.getMinIntrinsicHeight(72), 96);
    expect(
      box.getMaxIntrinsicWidth(double.infinity),
      moreOrLessEquals(171 + 36, epsilon: 0.01),
    );
  });

  testWidgets('what is asked about another width does not change what is '
      'drawn', (tester) async {
    await pumpTextAreas(tester, _text);
    final before = await _inkRows(tester);
    tester.renderObject<RenderBox>(textWithAreas)
      ..getMaxIntrinsicHeight(400)
      ..markNeedsPaint();
    await tester.pump();

    expect(await _inkRows(tester), before);
  });

  testWidgets('another text or another width makes the pieces again', (
    tester,
  ) async {
    final _Seen seen = [];
    final areas = [pressedArea(5, 14, seen: seen)];
    await pumpTextAreas(tester, _text, areas: areas);

    await pumpTextAreas(tester, _text, areas: areas, width: 200);
    expect(seen.last.value, const [Rect.fromLTRB(45, 2, 126, 21)]);

    await pumpTextAreas(
      tester,
      const [TextSpan(text: 'aaaa bb')],
      areas: areas,
      width: 200,
    );
    expect(seen.last.value, const [Rect.fromLTRB(45, 2, 63, 21)]);
  });

  testWidgets('the screen reader hears the text, and each area in it', (
    tester,
  ) async {
    await pumpTextAreas(tester, _text, areas: [pressedArea(5, 14)]);

    expect(
      tester.getSemantics(textWithAreas),
      isSemantics(label: 'aaaa bbbb cccc dddd'),
    );
    expect(find.semantics.byLabel('area'), findsOne);
  });
}

/// The rows of the screen with some ink.
Future<List<int>> _inkRows(WidgetTester tester) async {
  final photo = await capturePixels(tester);
  return [
    for (var y = 0; y < photo.height; y++)
      if ([for (var x = 0; x < 200; x++) photo.at(x, y)].any((it) => it.r < 1))
        y,
  ];
}
