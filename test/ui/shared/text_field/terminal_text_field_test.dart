import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_field.dart';

final TargetPlatformVariant _windows = TargetPlatformVariant.only(
  TargetPlatform.windows,
);

void main() {
  testWidgets('tells what is written, up to the most letters', (tester) async {
    final heard = <String>[];
    final field = await pumpField(
      tester,
      text: 'pão',
      maxLength: 5,
      onChanged: heard.add,
    );
    field.focus.requestFocus();
    await tester.pump();

    await tester.enterText(find.byType(EditableText), 'pães');
    await tester.enterText(find.byType(EditableText), 'pães doces');

    expect(heard, ['pães', 'pães ']);
    expect(field.text.text, 'pães ');
  }, variant: _windows);

  testWidgets('Enter submits one line and lets the focus go', (tester) async {
    final heard = <String>[];
    final field = await pumpField(tester, text: 'pão', onSubmitted: heard.add);
    field.focus.requestFocus();
    await tester.pump();

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(heard, ['pão']);
    expect(field.focus.hasFocus, isFalse);
  }, variant: _windows);

  testWidgets('only the one of many lines grows with the text', (tester) async {
    await pumpField(tester, text: 'uma linha que passa da largura do campo');
    expect(tester.getSize(find.byType(EditableText)).height, 24);

    await pumpField(
      tester,
      text: 'uma linha que passa da largura do campo\ne outra',
      isMultiline: true,
    );
    expect(tester.getSize(find.byType(EditableText)).height, 72);
    expect(find.byType(RawScrollbar), findsNothing);
  }, variant: _windows);

  testWidgets('the focus that the code gives selects nothing', (tester) async {
    final field = await pumpField(tester, text: 'comprar pão');

    field.focus.requestFocus();
    await tester.pump();

    expect(field.focus.hasFocus, isTrue);
    expect(field.text.selection.isCollapsed, isTrue);
  }, variant: _windows);

  testWidgets('the hint shows in fg3 only while nothing is written', (
    tester,
  ) async {
    final field = await pumpField(tester, hint: 'buscar');
    final colors = clayPalette(Tone.dark);
    expect(styleOf(tester, 'buscar')?.color, colors.fg3);

    field.text.text = 'x';
    await tester.pump();
    expect(find.text('buscar'), findsNothing);
    expect(_editable(tester).text?.style?.color, colors.fg);

    field.text.clear();
    await tester.pump();
    expect(find.text('buscar'), findsOneWidget);
  }, variant: _windows);

  testWidgets('it is read as a field, by its name and by what is written, and '
      'not by its hint', (tester) async {
    await pumpField(tester, text: 'pão', hint: 'o que fazer');
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(label: 'título', value: 'pão', isTextField: true),
    );

    await pumpField(tester, hint: 'o que fazer');
    expect(find.semantics.byLabel(RegExp('o que fazer')), findsNothing);
    expect(find.semantics.byLabel('título'), findsOne);
  }, variant: _windows);

  testWidgets('the mouse has the shape of the text cursor, and its right '
      'button opens nothing', (tester) async {
    await pumpField(tester, text: 'pão', hint: 'o que fazer');
    final mouse = await addMouse(tester);
    await mouse.moveTo(letterAt(20));
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.text,
    );
    final before = tester.allWidgets.length;

    await tester.tapAt(
      letterAt(1),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();

    expect(tester.allWidgets, hasLength(before));
  }, variant: _windows);

  for (final tone in Tone.values) {
    testWidgets(
      'the cursor is 1 px in the accent, and the selection shows only '
      'with the focus: ${tone.code}',
      (tester) async {
        final colors = clayPalette(tone);
        final field = await pumpField(tester, text: 'pão', tone: tone);
        field.text.selection = const TextSelection.collapsed(offset: 3);
        field.focus.requestFocus();
        await tester.pump();

        // Between the last letter and nothing.
        final row = fieldCorner.dy.toInt() + 12;
        final end = fieldCorner.dx.toInt() + 27;
        final cursor = await capturePixels(tester);
        expect(
          [for (var x = end - 2; x < end + 6; x++) cursor.at(x, row)]
              .where((color) => color == colors.accent),
          hasLength(1),
        );

        field.text.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 3,
        );
        await tester.pump();
        final selected = Color.alphaBlend(
          TerminalTints(colors, tone).selection,
          colors.bg,
        );
        // Above the letters, inside the line.
        final (x, y) = (fieldCorner.dx.toInt() + 4, fieldCorner.dy.toInt() + 4);
        expect(
          isCloseColor((await capturePixels(tester)).at(x, y), selected, 1),
          isTrue,
        );

        field.focus.unfocus();
        await tester.idle();
        await tester.pump();
        expect((await capturePixels(tester)).at(x, y), colors.bg);
      },
      variant: _windows,
    );
  }
}

RenderEditable _editable(WidgetTester tester) {
  return tester
      .state<EditableTextState>(find.byType(EditableText))
      .renderEditable;
}
