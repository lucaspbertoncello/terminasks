import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_tone_key.dart';
import '../support/input/press_with_control.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';

/// Clicks where the form has nothing: under its title, beside the first label.
Future<void> _clickOnNothing(WidgetTester tester) async {
  await tester.tapAt(
    tester.getTopRight(formBox) + const Offset(-6, 60),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump();
}

void main() {
  for (final field in ['titleField', 'descriptionField', 'startField']) {
    testWidgets('Ctrl+Enter saves from $field', (tester) async {
      await pumpDay(tester);
      await openNewTask(tester);
      await writeText(tester, 'Podar a roseira');
      await clickOn(tester, formEditable(field));
      await settleLayer(tester);

      await pressWithControl(tester, LogicalKeyboardKey.enter);
      await settleLayer(tester);

      expect(formBox, findsNothing);
      expect(formPart('picker'), findsNothing);
      expect(cardTitles(tester), ['Podar a roseira']);
    }, variant: onWindows);
  }

  testWidgets('the command key and Enter save too', (tester) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await settleLayer(tester);

    expect(cardTitles(tester), ['Podar a roseira']);
  }, variant: onWindows);

  testWidgets('with no field focused, Ctrl+Enter still saves', (tester) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');
    await _clickOnNothing(tester);
    expect(hasFocus(tester, formPart('titleField')), isFalse);

    await pressWithControl(tester, LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsNothing);
    expect(cardTitles(tester), ['Podar a roseira']);
  }, variant: onWindows);

  testWidgets('with no field focused, Esc still closes the form', (
    tester,
  ) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await _clickOnNothing(tester);
    expect(formBox, findsOneWidget);
    expect(hasFocus(tester, formPart('titleField')), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(formBox, findsNothing);
  }, variant: onWindows);

  testWidgets('Ctrl+Enter with no title goes to the title', (tester) async {
    await pumpDay(tester);
    await openNewTask(tester);
    await _clickOnNothing(tester);

    await pressWithControl(tester, LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(formBox, findsOneWidget);
    expect(hasFocus(tester, formPart('titleField')), isTrue);
  }, variant: onWindows);

  for (final (name, key, character) in [
    ('Esc', LogicalKeyboardKey.escape, null),
    ('?', LogicalKeyboardKey.slash, '?'),
    ('q', LogicalKeyboardKey.keyQ, 'q'),
  ]) {
    testWidgets('$name closes the help', (tester) async {
      await pumpDay(tester);
      layersOf(tester).open(const HelpLayer());
      await settleLayer(tester);

      expect(await tester.sendKeyEvent(key, character: character), isTrue);
      await tester.pump();

      expect(helpBox, findsNothing);
    }, variant: onWindows);
  }

  testWidgets('a click on the ground closes the help, and one inside of it '
      'does not', (tester) async {
    await pumpDay(tester);
    layersOf(tester).open(const HelpLayer());
    await settleLayer(tester);

    await clickOn(tester, helpBox);
    await tester.pump();
    expect(helpBox, findsOneWidget);
    // Its keys still work after the click.
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());

    await tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(helpBox, findsNothing);
  }, variant: onWindows);

  testWidgets('another key does nothing in the help, nor a held one that '
      'closes it', (tester) async {
    await pumpDay(tester);
    layersOf(tester).open(const HelpLayer());
    await settleLayer(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyN, character: 'n');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyX, character: 'x');
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyX, character: 'q');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyX);
    await settleLayer(tester);

    expect(helpBox, findsOneWidget);
    expect(formBox, findsNothing);
  }, variant: onWindows);

  for (final layer in const [
    TaskFormLayer(NewTaskTarget()),
    HelpLayer(),
    MonthCalendarLayer(),
  ]) {
    testWidgets('c changes no tone under the ${layer.runtimeType}, and does '
        'again as soon as it closes', (tester) async {
      final container = await pumpDay(tester);
      layersOf(tester).open(layer);
      await settleLayer(tester);
      if (layer is TaskFormLayer) {
        await _clickOnNothing(tester);
      }

      expect(await pressToneKey(tester), isFalse);
      expect(container.read(toneProvider), Tone.dark);
      expect(container.read(openLayerProvider), layer);

      layersOf(tester).close();
      await tester.pump();
      expect(await pressToneKey(tester), isTrue);
      expect(container.read(toneProvider), Tone.light);
      await settleLayer(tester);
    }, variant: onWindows);
  }
}
