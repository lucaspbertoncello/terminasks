import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/pump/pump_field.dart';

final TargetPlatformVariant _windows = TargetPlatformVariant.only(
  TargetPlatform.windows,
);

// How long a change waits before it can be undone alone.
const Duration _undoStep = Duration(milliseconds: 600);

void main() {
  testWidgets('Ctrl+A, C, X and V select, copy, cut and paste', (tester) async {
    final clipboard = FakeClipboard(tester);
    final field = await _pumpFocused(tester, 'pão');

    await pressWithControl(tester, LogicalKeyboardKey.keyA);
    expect(field.text.selection.textInside(field.text.text), 'pão');

    await pressWithControl(tester, LogicalKeyboardKey.keyC);
    expect(clipboard.text, 'pão');
    expect(field.text.text, 'pão');

    clipboard.text = null;
    await pressWithControl(tester, LogicalKeyboardKey.keyX);
    expect(clipboard.text, 'pão');
    expect(field.text.text, '');

    await pressWithControl(tester, LogicalKeyboardKey.keyV);
    await pressWithControl(tester, LogicalKeyboardKey.keyV);
    expect(field.text.text, 'pãopão');
    expect(field.text.selection, const TextSelection.collapsed(offset: 6));
  }, variant: _windows);

  testWidgets(
    'Ctrl+Z undoes, and Ctrl+Y and Ctrl+Shift+Z do again',
    (tester) async {
      final field = await _pumpFocused(tester, 'pão');
      await tester.pump(_undoStep);
      await tester.enterText(find.byType(EditableText), 'pão doce');
      await tester.pump(_undoStep);

      await pressWithControl(tester, LogicalKeyboardKey.keyZ);
      expect(field.text.text, 'pão');

      await pressWithControl(tester, LogicalKeyboardKey.keyY);
      expect(field.text.text, 'pão doce');

      await pressWithControl(tester, LogicalKeyboardKey.keyZ);
      expect(field.text.text, 'pão');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await pressWithControl(tester, LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(field.text.text, 'pão doce');
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );
}

/// A field with [text], the focus and the cursor at the end.
Future<ShownField> _pumpFocused(WidgetTester tester, String text) async {
  final field = await pumpField(tester, text: text);
  field.text.selection = TextSelection.collapsed(offset: text.length);
  field.focus.requestFocus();
  await tester.pump();
  return field;
}
