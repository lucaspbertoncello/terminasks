import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/look/look_differences.dart';
import '../support/look/today_look.dart';
import '../support/pixels/opacity_around.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_open_note.dart';
import '../support/pump/pump_writing.dart';

void main() {
  for (final tone in Tone.values) {
    for (final state in ['linkMenu', 'linkMenuHover']) {
      testWidgets('the menu is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state, file: 'notes_look.json');
        await pumpOpenNote(
          tester,
          id: 'moving',
          tone: tone,
          physicalSize: look.window,
        );
        final corner = look.parts['linkMenu']!.rect.topLeft;
        final mouse = await tester.startGesture(
          corner,
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryButton,
        );
        await mouse.up();
        await tester.pumpAndSettle();
        if (state == 'linkMenuHover') {
          await mouse.moveTo(tester.getCenter(linkMenuItem('copy')));
          await tester.pumpAndSettle();
        }

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path.split('/').first == 'linkMenu',
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }

  testWidgets('it opens from the point of the click, growing from its corner '
      'in 140 ms', (tester) async {
    await pumpNoteText(tester, '[casa]($exampleAddress)');
    final at = tester.getCenter(linkCalled('casa')) + const Offset(0, 0.5);

    await tester.tapAt(
      at,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pump();
    final small = tester.getRect(linkMenu);
    expect(small.topLeft, at);
    expect(opacityAround(tester, linkMenu), 0);
    await tester.pump(const Duration(milliseconds: 70));
    expect(opacityAround(tester, linkMenu), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 70));

    final whole = tester.getRect(linkMenu);
    expect(whole.topLeft, at);
    expect(whole.width, 220);
    expect(small.width, moreOrLessEquals(whole.width * 0.97));
    expect(small.height, moreOrLessEquals(whole.height * 0.97));
    expect(opacityAround(tester, linkMenu), 1);
  }, variant: onWindows);

  testWidgets('each key ends 6 px before the end of its line', (tester) async {
    await pumpNoteText(tester, '[casa]($exampleAddress)');

    await openLinkMenu(tester, letterPlace(0, 2));

    // Exact: the comparison with today lets a part be 1 px to either side.
    for (final name in linkMenuItems) {
      final line = linkMenuItem(name);
      final key = find.descendant(
        of: line,
        matching: find.byKey(const ValueKey('key')),
      );
      expect(
        tester.getRect(line).right - tester.getRect(key).right,
        moreOrLessEquals(6, epsilon: 0.01),
        reason: name,
      );
    }
  }, variant: onWindows);

  testWidgets('near the right side of the window it stays 8 px from it', (
    tester,
  ) async {
    await pumpNoteText(tester, '${'a' * 40} [casa]($exampleAddress)');

    await openLinkMenu(tester, letterPlace(0, 42));

    expect(tester.getRect(linkMenu).right, 1920 - 8);
  }, variant: onWindows);

  testWidgets('near the foot of the window it opens upwards', (tester) async {
    final scroll = await pumpNoteText(tester, longNote);
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pump();
    final link = tester.getCenter(linkCalled('último')) + const Offset(0, 0.5);

    await openLinkMenu(tester, link - tester.getTopLeft(noteTextPlace));

    expect(tester.getRect(linkMenu).bottomLeft, link);
  }, variant: onWindows);
}
