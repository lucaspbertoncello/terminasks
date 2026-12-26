import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/click_on.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final part in [null, 'title', 'box', 'move']) {
    testWidgets('the mouse selects as soon as it goes down on '
        '${part ?? 'the card'}, and the card takes the focus', (tester) async {
      final focus = _focusNode();
      final done = <String>[];
      await pumpCards(tester, [recordingCard(done, focus: focus)]);

      final mouse = await _press(
        tester,
        tester.getCenter(cardPart('t1', part)),
      );
      expect(done, contains('select'));
      expect(done.toSet(), {'select'});
      await tester.pump();

      expect(focus.hasPrimaryFocus, isTrue);
      await mouse.up();
    });
  }

  testWidgets('a press takes the focus from a text field beside it', (
    tester,
  ) async {
    final (field, card) = (_focusNode(), _focusNode());
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpCards(tester, [
      EditableText(
        controller: controller,
        focusNode: field,
        style: TerminalTypography(font: AppFont.geist).body,
        cursorColor: const Color(0xFFFFFFFF),
        backgroundCursorColor: const Color(0xFFFFFFFF),
      ),
      testCard(sampleTask(), focusNode: card),
    ]);
    field.requestFocus();
    await tester.pump();
    expect(field.hasPrimaryFocus, isTrue);

    await clickOn(tester, cardPart('t1', 'title'));
    await tester.pump();

    expect(card.hasPrimaryFocus, isTrue);
  }, variant: onWindows);

  testWidgets('a press on the card takes the focus from its own box', (
    tester,
  ) async {
    final focus = _focusNode();
    await pumpCards(tester, [testCard(sampleTask(), focusNode: focus)]);
    Focus.of(_contextIn(tester, 'box')).requestFocus();
    await tester.pump();
    expect(focus.hasPrimaryFocus, isFalse);

    await clickOn(tester, cardPart('t1', 'title'));
    await tester.pump();

    expect(focus.hasPrimaryFocus, isTrue);
  });

  testWidgets('a press anywhere else takes the focus away', (tester) async {
    final focus = _focusNode();
    await pumpCards(tester, [testCard(sampleTask(), focusNode: focus)]);
    focus.requestFocus();
    await tester.pump();

    await tester.tapAt(const Offset(900, 600), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(focus.hasFocus, isFalse);
  });

  for (final part in ['title', 'box', 'move']) {
    testWidgets('a finger selects on $part when it taps, not when it goes '
        'down', (tester) async {
      final focus = _focusNode();
      final done = <String>[];
      await pumpCards(tester, [recordingCard(done, focus: focus)]);

      final finger = await tester.startGesture(
        tester.getCenter(cardPart('t1', part)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(done, isEmpty);
      await finger.up();
      await tester.pump();

      expect(done.first, 'select');
      expect(focus.hasPrimaryFocus, isTrue);
    });
  }

  testWidgets('a finger that slides does not select', (tester) async {
    final done = <String>[];
    await pumpCards(tester, [recordingCard(done)]);

    await tester.drag(cardPart('t1'), const Offset(0, 60));

    expect(done, isEmpty);
  });

  testWidgets('the cursor is a hand over the card and the click one over its '
      'buttons', (tester) async {
    await pumpCards(tester, [testCard(sampleTask())]);
    final mouse = await addMouse(tester);
    final tracker = RendererBinding.instance.mouseTracker;

    await mouse.moveTo(tester.getCenter(cardPart('t1', 'title')));
    expect(tracker.debugDeviceActiveCursor(1), SystemMouseCursors.grab);

    for (final part in ['box', 'move']) {
      await mouse.moveTo(tester.getCenter(cardPart('t1', part)));
      expect(tracker.debugDeviceActiveCursor(1), SystemMouseCursors.click);
    }
  });
}

FocusNode _focusNode() {
  final node = FocusNode();
  addTearDown(node.dispose);
  return node;
}

/// Puts the mouse down at [place], and leaves it there.
Future<TestGesture> _press(WidgetTester tester, Offset place) {
  return tester.startGesture(place, kind: PointerDeviceKind.mouse);
}

/// A place inside what [part] draws, under its own focus.
BuildContext _contextIn(WidgetTester tester, String part) {
  return tester.element(
    find.descendant(of: cardPart('t1', part), matching: find.byType(Text)),
  );
}
