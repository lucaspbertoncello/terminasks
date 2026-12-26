import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/pump/pump_task_form.dart';

Finder get _list => find.byKey(const ValueKey('notePicker'));

/// What has the focus: the number of its line in the list, `create`, or the
/// name of the part of the form.
String? _focused() {
  String? name;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((it) {
    if (it.widget.key case ValueKey<String>(:final value)
        when value.startsWith('option:') ||
            const {'create', 'noteField', 'openNote'}.contains(value)) {
      name = value;
    }
    return name == null;
  });
  return name;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) =>
    pressInForm(tester, key);

void main() {
  testWidgets('the list opens on the chosen note, and Esc gives the focus back '
      'to the button', (tester) async {
    await pumpTaskForm(
      tester,
      form: formWithNote((id: 'moving', isNew: false)),
    );
    await clickOnForm(tester, 'noteField');
    expect(_list, findsOneWidget);
    expect(_focused(), 'option:3');

    await _press(tester, LogicalKeyboardKey.escape);

    expect(_list, findsNothing);
    expect(_focused(), 'noteField');
  });

  testWidgets('the arrows go around the list, with the line that creates, and '
      'Enter chooses', (tester) async {
    final shown = await pumpTaskForm(tester);
    await clickOnForm(tester, 'noteField');
    expect(_focused(), 'option:0');

    await _press(tester, LogicalKeyboardKey.arrowUp);
    expect(_focused(), 'create');
    await _press(tester, LogicalKeyboardKey.arrowDown);
    await _press(tester, LogicalKeyboardKey.arrowDown);
    expect(_focused(), 'option:1');
    await _press(tester, LogicalKeyboardKey.enter);

    expect(shown.log, ['note gifts']);
    expect(_list, findsNothing);
    expect(_focused(), 'noteField');
  });

  testWidgets('Space on nenhuma takes the note away', (tester) async {
    final shown = await pumpTaskForm(
      tester,
      form: formWithNote((id: 'gifts', isNew: false)),
    );
    await clickOnForm(tester, 'noteField');
    await _press(tester, LogicalKeyboardKey.arrowUp);

    await _press(tester, LogicalKeyboardKey.space);

    expect(shown.log, ['note null']);
    expect(find.text('nenhuma'), findsOneWidget);
  });

  testWidgets('the last line creates a note, and the list opens on it after '
      'that', (tester) async {
    final shown = await pumpTaskForm(tester);
    await clickOnForm(tester, 'noteField');

    await tester.tap(find.text('criar uma nota com o título da tarefa'));
    await tester.pumpAndSettle();

    expect(shown.log, ['new note']);
    expect(_list, findsNothing);
    expect(_focused(), 'noteField');
    await clickOnForm(tester, 'noteField');
    expect(_focused(), 'create');
  });

  testWidgets('Tab closes the list and leaves the focus on the button', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester);
    await clickOnForm(tester, 'noteField');

    await _press(tester, LogicalKeyboardKey.tab);

    expect(shown.log, isEmpty);
    expect(_list, findsNothing);
    expect(_focused(), 'noteField');
  });

  testWidgets('a note that the book does not have leaves the list on '
      'nenhuma', (tester) async {
    await pumpTaskForm(tester, form: formWithNote((id: 'gone', isNew: false)));

    await clickOnForm(tester, 'noteField');

    expect(_focused(), 'option:0');
  });
}
