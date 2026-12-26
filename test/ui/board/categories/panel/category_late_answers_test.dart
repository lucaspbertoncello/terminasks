import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/field_gestures.dart';
import '../../../../support/input/has_focus.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';

void main() {
  late Map<String, Completer<bool>> asked;

  setUp(() => asked = {});

  Future<List<String>> pumpAsking(WidgetTester tester) {
    return pumpLoggedPanel(
      tester,
      ask: (id) => (asked[id] = Completer()).future,
    );
  }

  testWidgets('of two that are asked about, only the last one shows, whichever '
      'is answered first', (tester) async {
    await pumpAsking(tester);
    await clickPart(tester, rowPart('a', 'delete'));
    await clickPart(tester, rowPart('b', 'delete'));

    asked['b']?.complete(true);
    await tester.pumpAndSettle();
    asked['a']?.complete(true);
    await tester.pumpAndSettle();

    expect(rowPart('b', 'question'), findsOne);
    expect(panelPart('question'), findsOne);
    expect(hasFocus(tester, rowPart('b', 'keep')), isTrue);
  }, variant: onWindows);

  testWidgets('a second click before the answer asks nothing more', (
    tester,
  ) async {
    final log = await pumpAsking(tester);

    await clickPart(tester, rowPart('a', 'delete'));
    await clickPart(tester, rowPart('a', 'delete'));

    expect(log, ['ask a']);
  }, variant: onWindows);

  testWidgets('an answer about a category that is gone shows nothing', (
    tester,
  ) async {
    await pumpAsking(tester);
    await clickPart(tester, rowPart('b', 'delete'));
    await pumpLoggedPanel(tester, categories: [twoCategories.first]);
    await focusField(tester, rowPart('a', 'name'));

    asked['b']?.complete(true);
    await tester.pumpAndSettle();

    expect(panelPart('question'), findsNothing);
    expect(hasFocus(tester, rowPart('a', 'name')), isTrue);
    expect(tester.takeException(), isNull);
  }, variant: onWindows);

  for (final (name, isAccepted) in [
    ('the answer comes', true),
    ('the name before is refused', false),
  ]) {
    testWidgets('what is written while a name is saved stays when $name', (
      tester,
    ) async {
      final answer = Completer<bool>();
      final log = await pumpLoggedPanel(tester, rename: (_) => answer.future);
      await writeIn(tester, rowPart('a', 'name'), 'Quintal');
      await pressEnterInField(tester);
      tester.testTextInput.enterText('Quintal da frente');

      answer.complete(isAccepted);
      await tester.pumpAndSettle();
      await pumpLoggedPanel(
        tester,
        categories: [
          blueCategory('a', isAccepted ? 'Quintal' : 'Casa'),
          twoCategories.last,
        ],
      );

      expect(textIn(tester, rowPart('a', 'name')), 'Quintal da frente');
      expect(log, ['rename a Quintal']);
    }, variant: onWindows);
  }

  testWidgets('the answers that come after the panel is gone do nothing', (
    tester,
  ) async {
    final renamed = Completer<bool>();
    final deleted = Completer<bool>();
    await pumpLoggedPanel(
      tester,
      ask: (id) =>
          id == 'a' ? Future.value(true) : (asked[id] = Completer()).future,
      rename: (_) => renamed.future,
      delete: (_) => deleted.future,
    );
    await clickPart(tester, rowPart('a', 'delete'));
    await clickPart(tester, rowPart('a', 'confirm'));
    await writeIn(tester, rowPart('b', 'name'), 'Quintal');
    await clickPart(tester, rowPart('b', 'delete'));

    await tester.pumpWidget(const SizedBox());
    asked['b']?.complete(true);
    renamed.complete(false);
    deleted.complete(true);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  }, variant: onWindows);

  testWidgets('a held Enter asks for the new category only once', (
    tester,
  ) async {
    await pumpLoggedPanel(tester);
    await writeIn(tester, panelPart('field'), 'Quintal');

    // Who takes the key keeps it from the system, which would tell the field.
    final first = await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    final repeat = await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);

    expect((first, repeat), (false, true));
  }, variant: onWindows);
}
