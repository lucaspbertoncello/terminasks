import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pump/pump_popover.dart';

const Offset _outside = Offset(700, 500);

void main() {
  testWidgets('a click opens the list, and another one closes it', (
    tester,
  ) async {
    await pumpPopover(tester, const Text('casa'));
    expect(popoverPanel, findsNothing);

    await clickOn(tester, popoverOwner);
    await tester.pump();
    expect(popoverPanel, findsOneWidget);

    // It does not close and open again.
    await clickOn(tester, popoverOwner);
    await tester.pump();
    expect(popoverPanel, findsNothing);
  });

  testWidgets('a click outside closes the list and still counts', (
    tester,
  ) async {
    var presses = 0;
    await _pumpOpen(tester, onGround: () => presses++);

    await tester.tapAt(_outside, kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(popoverPanel, findsNothing);
    expect(presses, 1);
  });

  testWidgets('a click in the list does not close it', (tester) async {
    var presses = 0;
    await _pumpOpen(tester, onGround: () => presses++);

    await clickOn(tester, find.text('casa'));
    await tester.tapAt(
      tester.getTopLeft(popoverPanel) + const Offset(2, 20),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(popoverPanel, findsOneWidget);
    expect(presses, 0);
  });

  testWidgets('Esc closes the list that a key opened', (tester) async {
    await pumpPopover(tester, const Text('casa'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(popoverPanel, findsOneWidget);

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.escape), isTrue);
    await tester.pump();

    expect(popoverPanel, findsNothing);
  });

  testWidgets('Esc also closes it after a click in the gap inside the list, '
      'which takes the focus from its owner', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await _pumpOpen(tester, ownerFocus: focus);
    focus.requestFocus();
    await tester.pump();
    expect(focus.hasFocus, isTrue);

    await tester.tapAt(
      tester.getTopLeft(popoverPanel) + const Offset(2, 20),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(focus.hasFocus, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(popoverPanel, findsNothing);
  });

  testWidgets('any other key goes on, and Esc too while the list is closed', (
    tester,
  ) async {
    await _pumpOpen(tester);
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.keyB), isFalse);
    expect(popoverPanel, findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.escape), isFalse);
  });

  testWidgets('a list that left the screen open takes no key', (tester) async {
    await _pumpOpen(tester);

    await tester.pumpWidget(const SizedBox());

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.escape), isFalse);
  });

  testWidgets('a new size of the window closes the list', (tester) async {
    await _pumpOpen(tester);

    // The window tells of a change that is not in its size.
    tester.binding.handleMetricsChanged();
    await tester.pump();
    expect(popoverPanel, findsOneWidget);

    tester.view.physicalSize = const Size(990, 600);
    await tester.pump();
    expect(popoverPanel, findsNothing);
  });

  testWidgets('the owner says to the screen reader whether it is open', (
    tester,
  ) async {
    await _pumpOpen(tester);

    expect(
      tester.getSemantics(popoverOwner),
      isSemantics(label: 'categoria', isExpanded: true),
    );
    expect(find.semantics.byLabel('casa'), findsOne);
  });
}

Future<void> _pumpOpen(
  WidgetTester tester, {
  VoidCallback? onGround,
  FocusNode? ownerFocus,
}) async {
  await pumpPopover(
    tester,
    const SizedBox(width: 150, height: 60, child: Text('casa')),
    onGround: onGround,
    ownerFocus: ownerFocus,
  );
  await clickOn(tester, popoverOwner);
  await tester.pumpAndSettle();
  expect(popoverPanel, findsOneWidget);
}
