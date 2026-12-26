import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/fakes/fake_note_page_actions.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_layers.dart';
import '../../../support/pump/pump_note_page.dart';

/// Shows the page with the focus on the title.
Future<FakeNotePageActions> _pump(WidgetTester tester) async {
  final actions = FakeNotePageActions();
  await pumpNotePage(tester, notePageOf(actions: actions));
  await clickOn(tester, noteTitle);
  await tester.pump();
  return actions;
}

void main() {
  testWidgets('each letter is told as it is typed', (tester) async {
    final actions = await _pump(tester);

    await writeText(tester, 'mudança ');
    await writeText(tester, 'mudança 2');

    expect(actions.calls, ['changeTitle mudança ', 'changeTitle mudança 2']);
  }, variant: onWindows);

  testWidgets('it stops at 60 letters', (tester) async {
    final actions = await _pump(tester);

    await writeText(tester, 'b' * 61);

    expect(titleText(tester).text, 'b' * 60);
    expect(actions.calls, ['changeTitle ${'b' * 60}']);
  }, variant: onWindows);

  for (final (name, key, call) in [
    ('Enter', LogicalKeyboardKey.enter, 'write'),
    ('Esc', LogicalKeyboardKey.escape, 'read'),
  ]) {
    testWidgets('$name asks to $call once, as it is pressed, and the focus '
        'stays', (tester) async {
      final actions = await _pump(tester);

      await tester.sendKeyDownEvent(key);
      expect(actions.calls, [call]);
      expect(await tester.sendKeyRepeatEvent(key), isTrue);
      await tester.sendKeyUpEvent(key);
      await tester.pump();

      expect(actions.calls, [call]);
      expect(hasFocus(tester, noteTitle), isTrue);
    }, variant: onWindows);
  }

  for (final tone in Tone.values) {
    testWidgets('emptied, it shows what goes there, in ${tone.code}', (
      tester,
    ) async {
      final actions = FakeNotePageActions();
      await pumpNotePage(tester, notePageOf(actions: actions), tone: tone);
      await clickOn(tester, noteTitle);
      await tester.pump();

      await writeText(tester, '');

      expect(actions.calls, ['changeTitle ']);
      expect(titleText(tester).text, isEmpty);
      final hint = styleOf(tester, 'título');
      expect(hint?.color, clayPalette(tone).fg3);
      expect(hint?.fontSize, 16);
      expect(hint?.fontWeight, FontWeight.w400);
    }, variant: onWindows);
  }

  testWidgets('the title of the book does not write in it, and the one of '
      'another folder either', (tester) async {
    await pumpNotePage(tester, notePageOf(book: bookNamed()));
    await clickOn(tester, noteTitle);
    await tester.pump();
    await writeText(tester, '');

    await pumpNotePage(
      tester,
      notePageOf(
        book: bookNamed(title: 'sem título', folder: 'obra'),
      ),
    );

    expect(find.text('pasta: obra'), findsOneWidget);
    expect(titleText(tester).text, isEmpty);
  }, variant: onWindows);

  testWidgets('a click puts the cursor and selects nothing', (tester) async {
    await _pump(tester);

    expect(titleText(tester).selection.isCollapsed, isTrue);
  }, variant: onWindows);

  testWidgets('the screen reader hears its name and what is in it', (
    tester,
  ) async {
    await pumpNotePage(tester, notePageOf());

    expect(
      tester.getSemantics(noteTitle),
      isSemantics(label: 'Título da nota', value: 'mudança', isTextField: true),
    );
  }, variant: onWindows);
}
