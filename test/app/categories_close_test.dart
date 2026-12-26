import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/field_gestures.dart';
import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_tone_key.dart';
import '../support/input/show_tooltip.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_categories_layer.dart';
import '../support/pump/pump_categories_panel.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/sound/recorded_sounds.dart';
import '../support/sound/steps/category_steps.dart';
import '../support/tasks/sample_task.dart';

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
}

Future<void> _clickOnGround(WidgetTester tester) {
  return tester.tapAt(besideTheBox, kind: PointerDeviceKind.mouse);
}

Future<void> _closeFromOutside(WidgetTester tester) async {
  layersOf(tester).close();
}

Future<void> _clickOnTitle(WidgetTester tester) async {
  await clickOn(tester, panelPart('title'));
  await tester.pump();
}

void main() {
  for (final (way, close) in <(String, Future<void> Function(WidgetTester))>[
    ('Esc', _escape),
    ('a click on the ground', _clickOnGround),
    ('who opened it', _closeFromOutside),
  ]) {
    testWidgets('closed by $way, the panel saves the name that was being '
        'written', (tester) async {
      final container = await pumpCategoriesLayer(tester);
      await writeIn(tester, rowPart('est', 'name'), 'Escola');

      await close(tester);
      await settleLayer(tester);

      expect(categoriesBox, findsNothing);
      expect(backdrop, findsNothing);
      final saved = await categoriesInDatabase(tester);
      expect(saved.map((category) => category.name), contains('Escola'));
      expect(container.read(statusMessageProvider), isNull);
    }, variant: onWindows);
  }

  testWidgets('closed over a name that cannot be, it is told, and the saved '
      'one stays', (tester) async {
    final container = await pumpCategoriesLayer(tester);
    await writeIn(tester, rowPart('est', 'name'), '');

    await _escape(tester);
    await settleLayer(tester);

    expect(categoriesBox, findsNothing);
    expect(
      container.read(statusMessageProvider)?.text,
      'dê um nome à categoria',
    );
    await openCategories(tester);
    expect(textIn(tester, rowPart('est', 'name')), 'Estudo');
  }, variant: onWindows);

  testWidgets('one Esc closes it whole with a question open, and it is heard '
      'once', (tester) async {
    final sounds = RecordedSounds();
    await pumpCategoriesLayer(tester, playSound: sounds.play);
    await clickPart(tester, rowPart('est', 'delete'));
    await settleLayer(tester);
    expect(panelPart('question'), findsOne);
    sounds.clear();

    await _escape(tester);
    await settleLayer(tester);

    expect(categoriesBox, findsNothing);
    expect(sounds.asked, [AppSound.close]);
  }, variant: onWindows);

  testWidgets('one Esc closes it with the name of a color in sight, and it is '
      'heard once', (tester) async {
    final sounds = RecordedSounds();
    await pumpCategoriesLayer(tester, playSound: sounds.play);
    await showTooltip(tester, tester.getCenter(rowPart('est', 'color:1')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('ciano'), findsOne);
    sounds.clear();

    await _escape(tester);
    await settleLayer(tester);

    expect(categoriesBox, findsNothing);
    expect(sounds.asked, [AppSound.close]);
  }, variant: onWindows);

  testWidgets('it gives the focus back to the selected card', (tester) async {
    await pumpDay(tester, tasks: [sampleTask()]);
    await clickOn(tester, cardPart('t1', 'title'));
    await settleLayer(tester);
    await openCategories(tester);
    expect(hasFocus(tester, cardPart('t1')), isFalse);

    await _escape(tester);
    await settleLayer(tester);

    expect(hasFocus(tester, cardPart('t1')), isTrue);
  }, variant: onWindows);

  testWidgets('with no card selected, it leaves the focus with the app, and '
      'the keys work', (tester) async {
    final container = await pumpCategoriesLayer(tester);

    await _escape(tester);
    await settleLayer(tester);

    expect(isWithFrame(), isTrue);
    expect(await pressToneKey(tester), isTrue);
    expect(container.read(toneProvider), Tone.light);
  }, variant: onWindows);

  testWidgets('with no field focused, the keys of the board do nothing, and '
      'Esc still closes it', (tester) async {
    final container = await pumpCategoriesLayer(tester);
    await _clickOnTitle(tester);
    expect(hasFocus(tester, categoriesBox), isFalse);

    expect(await pressToneKey(tester), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN, character: 'n');
    await settleLayer(tester);
    expect(container.read(toneProvider), Tone.dark);
    expect(container.read(openLayerProvider), const CategoriesLayer());

    await _escape(tester);
    await settleLayer(tester);
    expect(categoriesBox, findsNothing);
  }, variant: onWindows);
}
