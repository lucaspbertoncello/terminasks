import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/choice_list/choice_list.dart';

import '../input/click_on.dart';
import 'pump_popover.dart';
import 'pump_themed.dart';

/// The names of [count] choices.
List<String> choiceNames(int count) {
  return [for (var i = 0; i < count; i++) 'opção $i'];
}

/// The line number [index] of the list.
Finder choiceAt(int index) => find.byKey(ValueKey('option:$index'));

/// The number of the line that has the focus, or null when none has.
int? focusedChoice(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus?.context;
  int? index;
  focused?.visitAncestorElements((ancestor) {
    if (ancestor.widget.key case ValueKey<String>(:final value)
        when value.startsWith('option:')) {
      index = int.parse(value.split(':').last);
    }
    return index == null;
  });
  return index;
}

/// The list of the choices called [names], each with its name as its value.
/// The first one is of nothing.
ChoiceList choiceList(
  List<String> names, {
  int chosen = 0,
  double maxWidth = 360,
  ValueChanged<String?>? onChoose,
  VoidCallback? onClose,
}) {
  final values = [null, ...names.skip(1)];
  return ChoiceList(
    choices: [
      for (final (index, name) in names.indexed)
        (value: values[index], folder: null, label: name),
    ],
    chosen: values[chosen],
    maxWidth: maxWidth,
    onChoose: onChoose ?? (_) {},
    onClose: onClose ?? () {},
  );
}

/// Shows [list] alone, in the corner of the screen.
Future<void> pumpChoiceList(
  WidgetTester tester,
  ChoiceList list, {
  Tone tone = Tone.dark,
}) async {
  await pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 240, child: list),
    ),
    tone: tone,
  );
  await tester.pump();
}

/// Opens [list] in a popover with no padding, at least [minWidth] wide.
Future<void> pumpChoicesInPopover(
  WidgetTester tester,
  ChoiceList list, {
  double minWidth = 0,
  Tone tone = Tone.dark,
}) async {
  await pumpPopover(
    tester,
    list,
    shape: PopoverShape(minWidth: minWidth, padding: EdgeInsets.zero),
    tone: tone,
  );
  await clickOn(tester, popoverOwner);
  await tester.pumpAndSettle();
}
