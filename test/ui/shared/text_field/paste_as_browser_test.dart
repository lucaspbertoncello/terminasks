import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_field.dart';

void main() {
  for (final (pasted, inOneLine, inMany) in const [
    ('um\r\ndois', 'um dois', 'um\ndois'),
    ('um\rdois\ntrês', 'um dois três', 'um\ndois\ntrês'),
    ('um\n\ndois', 'um  dois', 'um\n\ndois'),
    ('um\r\ndois\r\n\n', 'um dois', 'um\ndois\n\n'),
  ]) {
    testWidgets('pasting ${_visible(pasted)}', (tester) async {
      FakeClipboard(tester, pasted);

      expect(await _paste(tester, over: 'a[]z'), 'a${inOneLine}z');
      expect(
        await _paste(tester, over: 'a[]z', isMultiline: true),
        'a${inMany}z',
      );
    }, variant: onWindows);
  }

  testWidgets('it takes the place of what was selected, tells the change and '
      'leaves the cursor after it', (tester) async {
    FakeClipboard(tester, 'bolo');
    final heard = <String>[];
    final field = await pumpField(
      tester,
      text: 'comprar pães já',
      onChanged: heard.add,
    );
    field.focus.requestFocus();
    // As many letters as what comes in.
    field.text.selection = const TextSelection(baseOffset: 12, extentOffset: 8);
    await tester.pump();

    await pressWithControl(tester, LogicalKeyboardKey.keyV);

    expect(heard, ['comprar bolo já']);
    expect(field.text.text, 'comprar bolo já');
    expect(field.text.selection, const TextSelection.collapsed(offset: 12));
  }, variant: onWindows);

  testWidgets('of what does not fit, only the beginning comes in', (
    tester,
  ) async {
    FakeClipboard(tester, '0123456789');
    final there = 'a' * 85;
    final field = await pumpField(tester, text: there, maxLength: 90);
    field.text.selection = const TextSelection.collapsed(offset: 0);
    field.focus.requestFocus();
    await tester.pump();

    await pressWithControl(tester, LogicalKeyboardKey.keyV);

    expect(field.text.text, '01234$there');
  }, variant: onWindows);

  testWidgets('the end of what was pasted is seen, also when it is longer than '
      'the field', (tester) async {
    FakeClipboard(tester, 'uma linha que passa da largura do campo');
    final field = await pumpField(tester);
    field.focus.requestFocus();
    field.text.selection = const TextSelection.collapsed(offset: 0);
    await tester.pump();

    await pressWithControl(tester, LogicalKeyboardKey.keyV);
    await tester.pumpAndSettle();

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    // After the cursor there is 1 px more, and the letters are not of whole
    // pixels.
    expect(position.pixels, closeTo(position.maxScrollExtent, 1.5));
    expect(position.pixels, greaterThan(0));
  }, variant: onWindows);

  testWidgets('an empty clipboard changes nothing', (tester) async {
    FakeClipboard(tester);

    expect(await _paste(tester, over: 'a[bc]d'), 'abcd');
  }, variant: onWindows);

  testWidgets('a clipboard that another program holds changes nothing, and is '
      'reported', (tester) async {
    FakeClipboard(tester, 'bolo').isHeld = true;

    expect(await _paste(tester, over: 'a[bc]d'), 'abcd');
    expect(tester.takeException(), isA<PlatformException>());
  }, variant: onWindows);

  testWidgets('a field that left the screen while the clipboard was read '
      'pastes nothing', (tester) async {
    final answer = Completer<void>();
    FakeClipboard(tester, 'bolo').delay = answer.future;
    final field = await pumpField(tester, text: 'pão');
    field.text.selection = const TextSelection.collapsed(offset: 3);
    final context = tester.element(find.byType(EditableText));

    Actions.invoke(
      context,
      const PasteTextIntent(SelectionChangedCause.keyboard),
    );
    await tester.pumpWidget(const SizedBox());
    answer.complete();
    await tester.pump();

    expect(field.text.text, 'pão');
  }, variant: onWindows);
}

/// What a field has after a paste [over] a text with the selection inside `[]`.
Future<String> _paste(
  WidgetTester tester, {
  required String over,
  bool isMultiline = false,
}) async {
  final field = await pumpField(
    tester,
    text: over.replaceAll(RegExp(r'[\[\]]'), ''),
    isMultiline: isMultiline,
  );
  field.focus.requestFocus();
  field.text.selection = TextSelection(
    baseOffset: over.indexOf('['),
    extentOffset: over.indexOf(']') - 1,
  );
  await tester.pump();
  await pressWithControl(tester, LogicalKeyboardKey.keyV);
  return field.text.text;
}

String _visible(String text) {
  return text.replaceAll('\r', r'\r').replaceAll('\n', r'\n');
}
