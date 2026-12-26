import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/turn_wheel.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/form_body_rect.dart';
import '../../../../support/pump/pump_task_form.dart';

/// Turns the wheel until the [side] of the start, from its top, is the first
/// row of the body.
Future<void> _hideTopOfStart(WidgetTester tester, double side) async {
  final body = formBodyRect(tester);
  final start = tester.getRect(formPart('startField'));
  await turnWheel(
    tester,
    body.centerLeft + const Offset(4, 0),
    Offset(0, start.top + side - body.top),
  );
  expect(tester.getRect(formPart('startField')).top, body.top - side);
}

void main() {
  testWidgets('in the smallest window the hours are never out of view', (
    tester,
  ) async {
    await pumpTaskForm(
      tester,
      form: essayForm().copyWith(
        isTitleMissing: true,
        failure: () => 'não deu para gravar',
      ),
      physicalSize: const Size(980, 640),
    );
    final body = formBodyRect(tester);
    final corner = body.topLeft + const Offset(4, 4);

    for (final wheel in [const Offset(0, 900), const Offset(0, -900)]) {
      await turnWheel(tester, corner, wheel);

      final start = tester.getRect(formPart('startField'));
      expect(start.top, greaterThan(body.top + 20));
      expect(start.bottom, lessThan(body.bottom - 20));
    }
  }, variant: onWindows);

  testWidgets('the click on an hour that is half out of view scrolls the body '
      'to it, and the list stays open by it', (tester) async {
    // Lower than the app lets its window be.
    await pumpTaskForm(
      tester,
      form: essayForm(),
      physicalSize: const Size(980, 340),
    );
    await _hideTopOfStart(tester, 20);

    await tester.tapAt(
      tester.getRect(formPart('startField')).bottomCenter - const Offset(0, 6),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    final start = tester.getRect(formPart('startField'));
    expect(start.top, greaterThan(formBodyRect(tester).top - 20));
    expect(formPart('picker'), findsOneWidget);
    final list = tester.getRect(formPart('picker'));
    expect(list.left, start.left);
    expect(
      list.top == start.bottom + 4 || list.bottom == start.top - 4,
      isTrue,
      reason: '$list by $start',
    );
  }, variant: onWindows);

  testWidgets('a refusal that scrolls the body to its line leaves the list of '
      'categories open by its field', (tester) async {
    late final ShownTaskForm shown;
    shown = await pumpTaskForm(
      tester,
      form: essayForm(),
      physicalSize: const Size(980, 640),
      onCreateCategory: (_) async {
        shown.form.value = shown.form.value.copyWith(failure: () => 'não deu');
        return false;
      },
    );
    await turnWheel(
      tester,
      formBodyRect(tester).topLeft + const Offset(4, 4),
      const Offset(0, 900),
    );
    await clickOnForm(tester, 'categoryField');
    final before = tester.getRect(formPart('categoryField'));
    await tester.enterText(formEditable('find'), 'viagem');

    await pressInForm(tester, LogicalKeyboardKey.enter);

    final field = tester.getRect(formPart('categoryField'));
    expect(field.top, lessThan(before.top));
    expect(tester.getRect(formPart('picker')).bottom, field.top - 4);
  }, variant: onWindows);
}
