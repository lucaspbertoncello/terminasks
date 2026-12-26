import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/text_field/terminal_text_field.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_layers.dart';
import '../../../support/pump/pump_themed.dart';

/// The room around the text, all of it of the field.
const EdgeInsets _room = EdgeInsets.fromLTRB(20, 10, 0, 16);

/// Shows a field of many lines at the corner of the screen, with what a note
/// asks of it, and gives its text.
Future<TextEditingController> _pump(
  WidgetTester tester, {
  String text = '',
  GlobalKey<EditableTextState>? editableKey,
  List<TextInputFormatter> formatters = const [],
  Map<Type, Action<Intent>> actions = const {},
}) async {
  final controller = TextEditingController(text: text);
  final focus = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focus.dispose);
  final style = TerminalTypography(font: AppFont.geist).body;
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 300,
        child: Actions(
          actions: actions,
          child: TerminalTextField(
            controller: controller,
            focusNode: focus,
            semanticLabel: 'texto',
            style: style,
            strut: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
            isMultiline: true,
            padding: _room,
            editableKey: editableKey,
            inputFormatters: formatters,
            mouseCursor: SystemMouseCursors.click,
          ),
        ),
      ),
    ),
  );
  focus.requestFocus();
  await tester.pump();
  return controller;
}

void main() {
  testWidgets('the key of who uses it reaches the text on the screen, inside '
      'the room around it', (tester) async {
    final key = GlobalKey<EditableTextState>();
    await _pump(tester, text: 'um\n😀\n', editableKey: key);

    final text = key.currentState!.renderEditable;

    expect(text.localToGlobal(Offset.zero), const Offset(20, 10));
    // An emoji and an empty line are as high as the others.
    expect(text.size, const Size(280, 72));
  }, variant: onWindows);

  testWidgets('a press on the room around the text takes the cursor to the '
      'nearest letter, and a drag from it selects', (tester) async {
    final controller = await _pump(tester, text: 'abcdef\nghi');

    await tester.tapAt(const Offset(5, 45), kind: PointerDeviceKind.mouse);
    await tester.pump(kDoubleTapTimeout);
    expect(controller.selection.extentOffset, 7);

    await tester.dragFrom(
      const Offset(5, 22),
      const Offset(15 + 18, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(kDoubleTapTimeout);
    expect(controller.selection.textInside(controller.text), 'ab');
  }, variant: onWindows);

  testWidgets('what is typed goes through what it was given', (tester) async {
    final controller = await _pump(
      tester,
      formatters: [FilteringTextInputFormatter.deny('a')],
    );

    await writeText(tester, 'banana');

    expect(controller.text, 'bnn');
  }, variant: onWindows);

  testWidgets('the mouse has the cursor it was given', (tester) async {
    await _pump(tester, text: 'abc');

    final mouse = await addMouse(tester);
    await mouse.moveTo(const Offset(25, 20));
    await tester.pump();

    expect(cursorOfMouse(), SystemMouseCursors.click);
  }, variant: onWindows);

  testWidgets('who is around it may paste in another way', (tester) async {
    FakeClipboard(tester, 'bolo');
    var asked = 0;
    final controller = await _pump(
      tester,
      actions: {
        PasteTextIntent: CallbackAction<PasteTextIntent>(
          onInvoke: (_) => asked++,
        ),
      },
    );

    await pressWithControl(tester, LogicalKeyboardKey.keyV);

    expect(asked, 1);
    expect(controller.text, isEmpty);
  }, variant: onWindows);
}
