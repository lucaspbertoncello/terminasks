import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/input/write_in_note.dart';
import '../../../support/oracle/oracle_notes.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_field.dart';

/// Where the caret is after an undo, when it is not where today's app has it:
/// where it was before the change.
const Map<String, EditingSelection> _undone = {
  'caixa pelo teclado, com link antes': (start: 13, end: 13),
};

Future<void> _take(
  WidgetTester tester,
  EditingStep step,
  FakeClipboard clipboard,
) async {
  final value = step.value ?? '';
  switch (step.step) {
    case 'type':
      await typeInNote(tester, value);
    case 'paste':
      clipboard.text = value;
      await pressWithControl(tester, LogicalKeyboardKey.keyV);
    case 'pasteBack':
      await pressWithControl(tester, LogicalKeyboardKey.keyV);
    case 'copy':
      await pressWithControl(tester, LogicalKeyboardKey.keyC);
    case 'cut':
      await pressWithControl(tester, LogicalKeyboardKey.keyX);
    case 'backspace':
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    case 'end':
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
    case 'enter':
      await pressEnterInNote(tester);
    case 'ctrlEnter':
      await pressWithControl(tester, LogicalKeyboardKey.enter);
    case 'undo':
      await undoInNote(tester);
    case 'redo':
      await pressWithControl(tester, LogicalKeyboardKey.keyY);
    default:
      fail('the step ${step.step} is not known');
  }
  await waitInNote(tester);
}

void main() {
  final cases = oracleEditingCases();

  test('every case of the file is here', () => expect(cases, hasLength(25)));

  for (final it in cases) {
    testWidgets(it.name, (tester) async {
      final clipboard = FakeClipboard(tester);
      final note = await pumpNoteField(tester, it.body);
      await waitInNote(tester);
      note.text.selection = TextSelection(
        baseOffset: it.select.start,
        extentOffset: it.select.end,
      );
      await waitInNote(tester);

      for (final (index, step) in it.steps.indexed) {
        await _take(tester, step, clipboard);

        final reason = 'after the step $index, ${step.step}';
        final caret = step.step == 'undo' ? _undone[it.name] : null;
        expect(shownInNote(tester), step.shown, reason: reason);
        expect(
          (start: note.text.selection.start, end: note.text.selection.end),
          caret ?? step.selection,
          reason: reason,
        );
        expect(note.text.body, step.body, reason: reason);
        if (step.copied case final copied?) {
          expect(clipboard.text, copied, reason: reason);
        }
        final message = tester.container().read(statusMessageProvider);
        expect(message?.text, step.message, reason: reason);
        expect(
          message?.kind,
          step.message == null ? null : StatusMessageKind.success,
        );
      }
      await tester.pump(const Duration(seconds: 1));
      expect(tester.container().read(statusMessageProvider), isNull);
    }, variant: onWindows);
  }

  testWidgets('a box that the keyboard turns is told, and a line with nothing '
      'to turn is not', (tester) async {
    final note = await pumpNoteField(tester, '[ ] caixa\ntexto');

    await pressWithControl(tester, LogicalKeyboardKey.enter);
    expect(note.boxes, 1);

    note.text.selection = TextSelection.collapsed(
      offset: note.text.text.length,
    );
    await pressWithControl(tester, LogicalKeyboardKey.enter);
    expect(note.boxes, 1);
    await tester.pump(const Duration(seconds: 1));
  }, variant: onWindows);

  testWidgets('Ctrl+Shift+Z does again too', (tester) async {
    final note = await pumpNoteField(tester, 'um');
    await waitInNote(tester);
    await typeInNote(tester, 'a');
    await waitInNote(tester);
    await undoInNote(tester);
    expect(note.text.text, 'um');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await undoInNote(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    expect(note.text.text, 'aum');
    expect(note.told, ['aum', 'um', 'aum']);
  }, variant: onWindows);
}
