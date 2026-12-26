import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/turn_wheel.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_writing.dart';

const Duration _frame = Duration(milliseconds: 16);

/// Slides two fingers down a trackpad over the note, 40 px at each of ten
/// frames, and rests them there. Who calls lifts them.
Future<TestGesture> _slideTwoFingers(WidgetTester tester) async {
  final place = tester.getCenter(noteTextPlace);
  final fingers = await tester.createGesture(kind: PointerDeviceKind.trackpad);
  await fingers.panZoomStart(place);
  for (var step = 1; step <= 10; step++) {
    await fingers.panZoomUpdate(place, pan: Offset(0, 40.0 * step));
    await tester.pump(_frame);
  }
  return fingers;
}

void main() {
  testWidgets('the wheel closes the menu, and the note stays where it stops', (
    tester,
  ) async {
    final scroll = await pumpWritingMenu(tester);
    final place = scroll.pixels;

    await turnWheel(
      tester,
      tester.getTopLeft(noteTextPlace) + const Offset(40, 40),
      const Offset(0, -240),
    );

    expect(linkMenu, findsNothing);
    expect(isInField(tester), isTrue);
    expect(scroll.pixels, place - 240);
  }, variant: onWindows);

  testWidgets('two turns of the wheel in the same frame both count', (
    tester,
  ) async {
    final scroll = await pumpWritingMenu(tester);
    final place = scroll.pixels;
    final wheel = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getTopLeft(noteTextPlace) + const Offset(40, 40));

    for (var frame = 0; frame < 3; frame++) {
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, -20)));
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, -20)));
      await tester.pump(_frame);
    }
    await tester.pumpAndSettle();

    expect(linkMenu, findsNothing);
    expect(isInField(tester), isTrue);
    expect(scroll.pixels, place - 120);
  }, variant: onWindows);

  testWidgets('two fingers close the menu and scroll as far as without it', (
    tester,
  ) async {
    final scroll = await pumpWritingMenu(tester);
    final place = scroll.pixels;

    final fingers = await _slideTwoFingers(tester);
    final reached = scroll.pixels;
    expect(linkMenu, findsNothing);
    // What is typed already goes to the note.
    expect(isInField(tester), isTrue);
    await fingers.panZoomEnd();
    await tester.pumpAndSettle();
    expect(isInField(tester), isTrue);
    expect(scroll.pixels, reached);

    scroll.jumpTo(place);
    await tester.pump();
    final again = await _slideTwoFingers(tester);
    expect(place - scroll.pixels, greaterThan(300));
    expect(scroll.pixels, reached);
    await again.panZoomEnd();
    await tester.pumpAndSettle();
  }, variant: onWindows);
}
