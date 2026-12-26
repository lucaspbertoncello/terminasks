import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/form/dialog/foot_line.dart';

import '../../../../support/pump/pump_themed.dart';

const Key _start = ValueKey('start');
const Key _end = ValueKey('end');

/// Shows a foot 300 wide, with a box of [start] at the left and one of [end] at
/// the right.
Future<void> _pump(
  WidgetTester tester, {
  Size? start,
  Size? end,
  double pixelRatio = 1,
}) {
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 300,
        child: FootLine(
          start: start == null ? null : _box(_start, start),
          end: end == null ? null : _box(_end, end),
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}

Widget _box(Key key, Size size) {
  return SizedBox.fromSize(
    key: key,
    size: size,
    child: const ColoredBox(color: Color(0xFFFFFFFF)),
  );
}

Rect _place(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

double _height(WidgetTester tester) {
  return tester.getSize(find.byType(FootLine)).height;
}

void main() {
  testWidgets('what fits with 8 px between them is on one line, each one in '
      'the middle of it and at its side', (tester) async {
    await _pump(tester, start: const Size(92, 20), end: const Size(200, 30));

    expect(_height(tester), 30);
    expect(_place(tester, _start), const Rect.fromLTWH(0, 5, 92, 20));
    expect(_place(tester, _end), const Rect.fromLTWH(100, 0, 200, 30));
  });

  testWidgets('what is in the middle of the line starts on a whole pixel, at '
      '1.25', (tester) async {
    // 25 and 38 physical pixels high, which leaves 6.5 above the lower one.
    const low = Size(80, 20);
    const high = Size(80, 30.4);
    for (final (start, end, key) in [(low, high, _start), (high, low, _end)]) {
      await _pump(tester, start: start, end: end, pixelRatio: 1.25);

      final top = _place(tester, key).top * 1.25;
      expect(top, moreOrLessEquals(top.roundToDouble(), epsilon: 0.001));
      expect(top, inInclusiveRange(6, 7));
    }
  });

  testWidgets('what does not fit takes two lines, 8 px apart, each one at its '
      'side', (tester) async {
    await _pump(tester, start: const Size(93, 20), end: const Size(200, 30));

    expect(_height(tester), 58);
    expect(_place(tester, _start), const Rect.fromLTWH(0, 0, 93, 20));
    expect(_place(tester, _end), const Rect.fromLTWH(100, 28, 200, 30));
  });

  testWidgets('one of them alone is at its side', (tester) async {
    await _pump(tester, start: const Size(300, 20));
    expect(_height(tester), 20);
    expect(_place(tester, _start), const Rect.fromLTWH(0, 0, 300, 20));

    await _pump(tester, end: const Size(200, 30));
    expect(_height(tester), 30);
    expect(_place(tester, _end), const Rect.fromLTWH(100, 0, 200, 30));
  });

  testWidgets('a click reaches each of them in two lines', (tester) async {
    await _pump(tester, start: const Size(93, 20), end: const Size(200, 30));

    for (final key in [_start, _end]) {
      expect(
        tester
            .hitTestOnBinding(_place(tester, key).center)
            .path
            .map((entry) => entry.target),
        contains(tester.renderObject(find.byKey(key))),
      );
    }
  });
}
