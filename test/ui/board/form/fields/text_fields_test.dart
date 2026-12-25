import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/field_box/field_box.dart';

import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

String _written(WidgetTester tester, String field) {
  return tester.widget<EditableText>(formEditable(field)).controller.text;
}

bool _showsFocus(WidgetTester tester, String field) {
  return tester
      .widget<FieldBox>(
        find.descendant(of: formPart(field), matching: find.byType(FieldBox)),
      )
      .isFocused;
}

void main() {
  for (final (field, name, most) in [
    ('titleField', 'title', 90),
    ('descriptionField', 'description', 280),
  ]) {
    testWidgets('$field tells each letter, up to $most', (tester) async {
      final shown = await pumpTaskForm(tester);
      await tester.tap(formEditable(field), kind: PointerDeviceKind.mouse);
      await tester.pump();

      await tester.enterText(formEditable(field), 'p');
      await tester.enterText(formEditable(field), 'pa');
      expect(shown.log, ['$name p', '$name pa']);
      await tester.enterText(formEditable(field), 'a' * (most + 5));

      expect(_written(tester, field), 'a' * most);
    }, variant: onWindows);
  }

  testWidgets('the fields start with what the form has', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    expect(_written(tester, 'titleField'), 'Entregar o trabalho de história');
    expect(
      _written(tester, 'descriptionField'),
      'Conferir as notas de rodapé e mandar pelo portal.',
    );
    expect(_written(tester, 'startField'), '14:00');
    expect(_written(tester, 'endField'), '15:30');
  }, variant: onWindows);

  for (final (how, reach) in [
    (
      'a click',
      (WidgetTester tester) => tester.tap(
        formEditable('descriptionField'),
        kind: PointerDeviceKind.mouse,
      ),
    ),
    ('Tab', pressTab),
  ]) {
    testWidgets('the description shows the accent border and the ring with the '
        'focus of $how', (tester) async {
      await pumpTaskForm(tester);
      expect(_showsFocus(tester, 'descriptionField'), isFalse);

      await reach(tester);
      await tester.pumpAndSettle();

      expect(_showsFocus(tester, 'descriptionField'), isTrue);
    }, variant: onWindows);
  }

  testWidgets('a click in the box, away from the text, writes there', (
    tester,
  ) async {
    await pumpTaskForm(tester, hasTitleFocus: false);

    for (final field in [
      'titleField',
      'descriptionField',
      'startField',
      'endField',
    ]) {
      await tester.tapAt(
        tester.getTopLeft(formPart(field)) + const Offset(3, 3),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<EditableText>(formEditable(field)).focusNode.hasFocus,
        isTrue,
        reason: field,
      );
    }
  }, variant: onWindows);
}
