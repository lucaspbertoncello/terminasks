import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';

/// Whether all of [part] is in sight in the place of the text.
bool _isSeen(WidgetTester tester, Finder part) {
  final room = tester.getRect(noteTextPlace);
  final rect = tester.getRect(part);
  return rect.top >= room.top && rect.bottom <= room.bottom;
}

void main() {
  testWidgets('with the note in the middle, Tab goes from the text to its '
      'first link, which comes into sight, and so does the last', (
    tester,
  ) async {
    final position = await pumpNoteText(tester, longNote);
    position.jumpTo(700);
    await tester.pump();

    await pressTab(tester);
    expect(hasFocus(tester, linkCalled('primeiro')), isTrue);
    expect(_isSeen(tester, linkCalled('primeiro')), isTrue);

    await pressTab(tester);
    await pressTab(tester);
    expect(hasFocus(tester, linkCalled('último')), isTrue);
    expect(_isSeen(tester, linkCalled('último')), isTrue);
  }, variant: onWindows);

  testWidgets('a link at the end of a line with 2,000 letters comes into '
      'sight in the smallest window', (tester) async {
    await pumpNoteText(
      tester,
      '${'palavra ' * 250}[fim]($exampleAddress)',
      physicalSize: const Size(980, 640),
    );
    expect(_isSeen(tester, linkCalled('fim')), isFalse);

    await pressTab(tester);

    expect(hasFocus(tester, linkCalled('fim')), isTrue);
    expect(_isSeen(tester, linkCalled('fim')), isTrue);
  }, variant: onWindows);

  testWidgets('a click on a link half out of sight scrolls nothing', (
    tester,
  ) async {
    final position = await pumpNoteText(tester, longNote);
    position.jumpTo(26);
    await tester.pump();

    await tester.tapAt(
      tester.getRect(linkCalled('primeiro')).bottomCenter - const Offset(0, 3),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(hasFocus(tester, linkCalled('primeiro')), isTrue);
    expect(position.pixels, 26);
  }, variant: onWindows);

  testWidgets(
    'Shift+Tab from out of the text brings its last link into sight',
    (tester) async {
      final position = await pumpNoteText(tester, longNote);
      for (var press = 0; press < 4; press++) {
        await pressTab(tester);
      }
      expect(hasFocus(tester, noteTextPlace), isFalse);
      position.jumpTo(0);
      await tester.pump();

      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await tester.pump();

      expect(hasFocus(tester, linkCalled('último')), isTrue);
      expect(_isSeen(tester, linkCalled('último')), isTrue);
    },
    variant: onWindows,
  );

  testWidgets('the window that gets the focus back scrolls nothing', (
    tester,
  ) async {
    final position = await pumpNoteText(tester, longNote);
    await pressTab(tester);
    expect(hasFocus(tester, linkCalled('primeiro')), isTrue);
    position.jumpTo(700);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(hasFocus(tester, linkCalled('primeiro')), isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(hasFocus(tester, linkCalled('primeiro')), isTrue);
    expect(position.pixels, 700);
  }, variant: onWindows);
}
