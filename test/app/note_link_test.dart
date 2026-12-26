import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_links.dart';
import '../support/pump/pump_notes.dart';

/// Whether the text of a field of the panel has the focus.
bool _isWriting(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused?.findAncestorWidgetOfExactType<EditableText>() != null;
}

void main() {
  testWidgets('the link opens the panel at the note, with the focus on its '
      'reading, and the card is left alone', (tester) async {
    final container = await pumpNoteLinks(tester);

    await followNoteLink(tester, 'a');

    expect(container.read(notesPanelProvider).isOpen, isTrue);
    expect(container.read(notesPanelProvider).noteId, 'moving');
    expect(placeInFocus(tester), textPlace);
    expect(_isWriting(tester), isFalse);
    expect(container.read(selectedTaskProvider), isNull);
    expect(container.read(openLayerProvider), isNull);
  }, variant: onWindows);

  testWidgets('an empty note is to be written', (tester) async {
    await pumpNoteLinks(tester);

    await followNoteLink(tester, 'b');

    expect(_isWriting(tester), isTrue);
  }, variant: onWindows);

  testWidgets('with the panel on another note, the link changes to its own', (
    tester,
  ) async {
    final container = await pumpNoteLinks(tester);
    await followNoteLink(tester, 'b');

    await followNoteLink(tester, 'a');

    expect(container.read(notesPanelProvider).noteId, 'moving');
    expect(placeInFocus(tester), textPlace);
    expect(_isWriting(tester), isFalse);
  }, variant: onWindows);

  testWidgets('with the panel reading that note, the focus goes back to it', (
    tester,
  ) async {
    await pumpNoteLinks(tester);
    await followNoteLink(tester, 'a');
    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(placeInFocus(tester), isNull);

    await followNoteLink(tester, 'a');

    expect(placeInFocus(tester), textPlace);
    expect(_isWriting(tester), isFalse);
  }, variant: onWindows);

  testWidgets('with the panel writing that note, the focus goes to its text', (
    tester,
  ) async {
    await pumpNoteLinks(tester);
    await followNoteLink(tester, 'a');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(_isWriting(tester), isTrue);

    await followNoteLink(tester, 'a');

    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);

  testWidgets('an empty note that is open and being read is written again', (
    tester,
  ) async {
    await pumpNoteLinks(tester);
    await followNoteLink(tester, 'b');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(_isWriting(tester), isFalse);

    await followNoteLink(tester, 'b');

    expect(_isWriting(tester), isTrue);
  }, variant: onWindows);

  testWidgets('closing the panel gives the focus back to the card that was '
      'selected before the link', (tester) async {
    final container = await pumpNoteLinks(tester);
    await clickOn(tester, cardPart('b', 'title'));
    await tester.pumpAndSettle();

    await followNoteLink(tester, 'a');
    await clickOn(tester, notesButton);
    await settleLayer(tester);

    expect(container.read(selectedTaskProvider), 'b');
    final focused = FocusManager.instance.primaryFocus?.context;
    expect(
      focused?.findAncestorWidgetOfExactType<FocusTraversalGroup>()?.key,
      const ValueKey('card:b'),
    );
  }, variant: onWindows);
}
