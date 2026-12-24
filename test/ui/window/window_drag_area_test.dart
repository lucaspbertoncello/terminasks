import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/window/window_drag_area.dart';

import '../../support/fake_app_window.dart';

const Offset _inside = Offset(200, 20);

void main() {
  for (final kind in [
    PointerDeviceKind.mouse,
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  ]) {
    testWidgets('dragging it with the ${kind.name} moves the window', (
      tester,
    ) async {
      final window = await _pumpArea(tester);

      await tester.dragFrom(_inside, const Offset(60, 0), kind: kind);
      await tester.pump(kDoubleTapMinTime);

      expect(window.calls, ['startDragging']);
    });
  }

  testWidgets('scrolling over it with two fingers does nothing', (
    tester,
  ) async {
    final window = await _pumpArea(tester);

    final fingers = await tester.createGesture(
      kind: PointerDeviceKind.trackpad,
    );
    await fingers.panZoomStart(_inside);
    await fingers.panZoomUpdate(_inside, pan: const Offset(0, 60));
    await fingers.panZoomEnd();

    expect(window.calls, isEmpty);
  });

  testWidgets('a double click maximizes or restores', (tester) async {
    final window = await _pumpArea(tester);

    await tester.tapAt(_inside, kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapMinTime);
    await tester.tapAt(_inside, kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapMinTime);

    expect(window.calls, ['toggleMaximized']);
  });

  testWidgets('one click does nothing', (tester) async {
    final window = await _pumpArea(tester);

    await tester.tapAt(_inside, kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapTimeout);

    expect(window.calls, isEmpty);
  });

  testWidgets('the screen reader does not see it', (tester) async {
    await _pumpArea(tester);

    expect(
      find.semantics.byPredicate(
        (node) => node.getSemanticsData().actions != 0,
      ),
      findsNothing,
    );
  });
}

Future<FakeAppWindow> _pumpArea(WidgetTester tester) {
  return pumpInWindow(
    tester,
    const SizedBox(width: 400, height: 40, child: WindowDragArea()),
  );
}
