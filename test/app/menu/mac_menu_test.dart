import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/menu/mac_menu.dart';

import '../../support/fakes/fake_clipboard.dart';
import '../../support/pump/pump_field_over_button.dart';

const MethodChannel _channel = MethodChannel('terminasks/menu');

// How long a change waits before it can be undone alone.
const Duration _undoStep = Duration(milliseconds: 600);

const TextSelection _firstWord = TextSelection(baseOffset: 0, extentOffset: 3);

final TargetPlatformVariant _onMac = TargetPlatformVariant.only(
  TargetPlatform.macOS,
);

void main() {
  setUp(() {
    listenToMacMenu();
    addTearDown(() => _channel.setMethodCallHandler(null));
  });

  test('every item does what its key does', () {
    for (final MapEntry(key: name, value: intent) in macMenuIntents.entries) {
      expect(_causeOf(intent), SelectionChangedCause.keyboard, reason: name);
    }
  });

  testWidgets('undo takes the last change back', (tester) async {
    final shown = await _pumpWriting(tester, 'pão');
    await _write(tester, 'pão doce');

    await _choose(tester, 'undo');

    expect(shown.text.text, 'pão');
  }, variant: _onMac);

  testWidgets('redo makes the change again', (tester) async {
    final shown = await _pumpWriting(tester, 'pão');
    await _write(tester, 'pão doce');
    await _choose(tester, 'undo');
    expect(shown.text.text, 'pão');

    await _choose(tester, 'redo');

    expect(shown.text.text, 'pão doce');
  }, variant: _onMac);

  testWidgets('cut takes what is selected to the clipboard', (tester) async {
    final clipboard = FakeClipboard(tester, 'antes');
    final shown = await _pumpWriting(tester, 'pão doce');
    shown.text.selection = _firstWord;

    await _choose(tester, 'cut');

    expect(clipboard.text, 'pão');
    expect(shown.text.text, ' doce');
    expect(shown.text.selection, const TextSelection.collapsed(offset: 0));
  }, variant: _onMac);

  testWidgets('copy leaves the text as it was', (tester) async {
    final clipboard = FakeClipboard(tester, 'antes');
    final shown = await _pumpWriting(tester, 'pão doce');
    shown.text.selection = _firstWord;

    await _choose(tester, 'copy');

    expect(clipboard.text, 'pão');
    expect(shown.text.text, 'pão doce');
    expect(shown.text.selection, _firstWord);
  }, variant: _onMac);

  testWidgets('paste takes the place of what is selected', (tester) async {
    final clipboard = FakeClipboard(tester, 'bolo');
    final shown = await _pumpWriting(tester, 'pão doce');
    shown.text.selection = _firstWord;

    await _choose(tester, 'paste');

    expect(clipboard.text, 'bolo');
    expect(shown.text.text, 'bolo doce');
    expect(shown.text.selection, const TextSelection.collapsed(offset: 4));
  }, variant: _onMac);

  testWidgets('selectAll selects the whole text', (tester) async {
    final clipboard = FakeClipboard(tester, 'antes');
    final shown = await _pumpWriting(tester, 'pão doce');

    await _choose(tester, 'selectAll');

    expect(shown.text.selection.textInside(shown.text.text), 'pão doce');
    expect(shown.text.text, 'pão doce');
    expect(clipboard.text, 'antes');
  }, variant: _onMac);

  testWidgets('without the focus, the field stays as it is', (tester) async {
    final shown = await pumpFieldOverButton(tester, 'pão doce');

    await _expectNoChange(tester, shown, macMenuIntents.keys);
  }, variant: _onMac);

  testWidgets('with the focus on a button, nothing changes', (tester) async {
    final shown = await pumpFieldOverButton(tester, 'pão doce');
    shown.button.requestFocus();
    await tester.pump();
    expect(shown.button.hasPrimaryFocus, isTrue);

    await _expectNoChange(tester, shown, macMenuIntents.keys);
  }, variant: _onMac);

  testWidgets('a name that it does not know changes nothing', (tester) async {
    final shown = await _pumpWriting(tester, 'pão doce');

    await _expectNoChange(tester, shown, ['delete']);
  }, variant: _onMac);

  testWidgets('before the app is drawn, nothing breaks', (tester) async {
    expect(primaryFocus?.context, isNull);

    for (final name in macMenuIntents.keys) {
      await _choose(tester, name);
    }
  }, variant: _onMac);
}

/// What [intent] says that changed the text, or null when it does not say.
SelectionChangedCause? _causeOf(Intent intent) {
  return switch (intent) {
    UndoTextIntent(:final cause) ||
    RedoTextIntent(:final cause) ||
    CopySelectionTextIntent(:final cause) ||
    PasteTextIntent(:final cause) ||
    SelectAllTextIntent(:final cause) => cause,
    _ => null,
  };
}

/// Chooses the item called [name], as the system does. An error of who hears it
/// is thrown here.
Future<void> _choose(WidgetTester tester, String name) async {
  ByteData? reply;
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    _channel.name,
    _channel.codec.encodeMethodCall(MethodCall(name)),
    (data) => reply = data,
  );
  _channel.codec.decodeEnvelope(reply!);
  await tester.pump();
}

Future<void> _expectNoChange(
  WidgetTester tester,
  FieldOverButton shown,
  Iterable<String> names,
) async {
  final clipboard = FakeClipboard(tester, 'bolo');
  shown.text.selection = _firstWord;
  final before = shown.text.value;

  for (final name in names) {
    await _choose(tester, name);

    expect(shown.text.value, before, reason: name);
    expect(clipboard.text, 'bolo', reason: name);
  }
}

Future<void> _write(WidgetTester tester, String text) async {
  await tester.pump(_undoStep);
  await tester.enterText(find.byType(EditableText), text);
  await tester.pump(_undoStep);
}

/// A field with [text], the focus and the cursor at the end.
Future<FieldOverButton> _pumpWriting(WidgetTester tester, String text) async {
  final shown = await pumpFieldOverButton(tester, text);
  shown.text.selection = TextSelection.collapsed(offset: text.length);
  shown.field.requestFocus();
  await tester.pump();
  return shown;
}
