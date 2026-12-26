import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/backup/example_key.dart';
import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/look/written_pieces.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_themed.dart';

/// Shows a covered field with [secret] written in it, with the focus.
Future<TextEditingController> _pump(WidgetTester tester, String secret) async {
  final controller = TextEditingController();
  final focus = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focus.dispose);
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 500,
        child: TerminalTextField(
          controller: controller,
          focusNode: focus,
          semanticLabel: 'chave secreta',
          style: TerminalTypography(font: AppFont.geist).body,
          isObscured: true,
        ),
      ),
    ),
  );
  focus.requestFocus();
  await tester.pump();
  await tester.enterText(find.byType(EditableText), secret);
  await tester.pump();
  return controller;
}

String _shown(WidgetTester tester) {
  return writtenPieces(
    tester,
    find.byType(TerminalTextField),
  ).map((piece) => piece.$1).join();
}

void main() {
  testWidgets('shows a dot for each letter, and none of the text', (
    tester,
  ) async {
    final secret = exampleKey.secret;

    final controller = await _pump(tester, secret);

    expect(controller.text, secret);
    expect(_shown(tester), '•' * 40);
  }, variant: onWindows);

  testWidgets('the screen reader hears the dots', (tester) async {
    final semantics = tester.ensureSemantics();

    await _pump(tester, exampleKey.secret);

    final node = tester.getSemantics(find.byType(TerminalTextField));
    expect(node.value, '•' * 40);
    expect(node.label, 'chave secreta');
    semantics.dispose();
  }, variant: onWindows);

  testWidgets('what is in it is neither copied nor cut', (tester) async {
    final clipboard = FakeClipboard(tester);
    final controller = await _pump(tester, exampleKey.secret);
    await pressWithControl(tester, LogicalKeyboardKey.keyA);

    await pressWithControl(tester, LogicalKeyboardKey.keyC);
    await pressWithControl(tester, LogicalKeyboardKey.keyX);
    await tester.pump();

    expect(controller.selection.textInside(controller.text), controller.text);
    expect(controller.text, exampleKey.secret);
    expect(clipboard.text, isNull);
  }, variant: onWindows);
}
