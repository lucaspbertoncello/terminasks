import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pump/agenda_item_samples.dart';
import '../../../support/pump/pump_agenda_item.dart';

final Finder _box = find.byKey(const ValueKey('box'));

// The curve of the pop in today's app.
const Cubic _back = Cubic(0.34, 1.42, 0.64, 1);

/// How wide the box is when the pop has gone [elapsed] of its 300 ms.
Matcher _popped(int elapsed) {
  final scale = 1.4 - 0.4 * _back.transform(elapsed / 300);
  return moreOrLessEquals(13 * scale, epsilon: 0.01);
}

/// How wide the box is when the mouse has been on it for [elapsed] of the 140 ms
/// in which it grows.
Matcher _grown(int elapsed) {
  final scale = 1 + 0.08 * Curves.ease.transform(elapsed / 140);
  return moreOrLessEquals(13 * scale, epsilon: 0.001);
}

void main() {
  testWidgets('the box grows little by little under the mouse', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());
    final mouse = await addMouse(tester);

    await mouse.moveTo(tester.getCenter(_box));
    await tester.pump();
    expect(tester.getRect(_box).width, _grown(0));
    await tester.pump(const Duration(milliseconds: 70));
    expect(tester.getRect(_box).width, _grown(70));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getRect(_box).width, _grown(130));
    await tester.pump(const Duration(milliseconds: 10));

    expect(tester.getRect(_box).width, _grown(140));
  });

  testWidgets('the pop takes the place of the growth of the mouse, which '
      'comes back at its end', (tester) async {
    await pumpAgendaItem(tester, sampleBlock());
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(_box));
    await tester.pumpAndSettle();
    final underMouse = moreOrLessEquals(13 * 1.08, epsilon: 0.01);
    expect(tester.getRect(_box).width, underMouse);

    await pumpAgendaItem(tester, sampleBlock(isPopping: true));
    await tester.pump();
    expect(tester.getRect(_box).width, _popped(0));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.getRect(_box).width, _popped(150));
    await tester.pump(const Duration(milliseconds: 140));
    expect(tester.getRect(_box).width, _popped(290));
    await tester.pump(const Duration(milliseconds: 10));

    expect(tester.getRect(_box).width, underMouse);
    await tester.pumpAndSettle();
    expect(tester.getRect(_box).width, underMouse);
  });
}
