import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

const Size _smallest = Size(980, 640);

/// Gives the form the reason [why] it was not saved.
Future<void> _refuse(
  WidgetTester tester,
  ShownTaskForm shown,
  String why,
) async {
  shown.form.value = shown.form.value.copyWith(failure: () => why);
  await tester.pumpAndSettle();
}

ScrollPosition _bodyPosition(WidgetTester tester) {
  return Scrollable.of(tester.element(formPart('categoryField'))).position;
}

/// Whether the whole of [why] is between the head and the foot.
void _expectInView(WidgetTester tester, String why) {
  final body = tester.getRect(
    find.ancestor(
      of: formPart('categoryField'),
      matching: find.byType(SingleChildScrollView),
    ),
  );
  final line = tester.getRect(find.text(why));

  expect(line.top, greaterThanOrEqualTo(body.top));
  expect(line.bottom, lessThanOrEqualTo(body.bottom));
}

void main() {
  testWidgets('in the smallest window the body scrolls to a refusal, and the '
      'title keeps the focus', (tester) async {
    final shown = await pumpTaskForm(tester, physicalSize: _smallest);

    await _refuse(tester, shown, 'não deu para gravar');

    _expectInView(tester, 'não deu para gravar');
    expect(shown.titleFocus.hasPrimaryFocus, isTrue);
  }, variant: onWindows);

  testWidgets('the body scrolls again to another refusal', (tester) async {
    final shown = await pumpTaskForm(tester, physicalSize: _smallest);
    await _refuse(tester, shown, 'não deu para gravar');
    _bodyPosition(tester).jumpTo(0);
    await tester.pump();

    await _refuse(tester, shown, 'o disco está cheio');

    _expectInView(tester, 'o disco está cheio');
  }, variant: onWindows);
}
