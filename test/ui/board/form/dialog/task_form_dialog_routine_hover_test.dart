import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/look/look_differences.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

const String _file = 'routine_look.json';

/// Stops the mouse on the part [name] and compares it, and nothing else, with
/// [look].
Future<List<String>> _differencesUnderMouse(
  WidgetTester tester,
  String name,
  TodayLook look, {
  required Tone tone,
}) async {
  await (await addMouse(tester)).moveTo(tester.getCenter(formPart(name)));
  await tester.pumpAndSettle();
  return lookDifferences(
    tester,
    look,
    tone: tone,
    covers: (path) => path == 'form/$name',
  );
}

void main() {
  for (final tone in Tone.values) {
    for (final name in ['repeat:every', 'weekday:2']) {
      testWidgets('$name under the mouse is the one of today, in '
          '${tone.code}', (tester) async {
        await pumpTaskForm(
          tester,
          form: routineNewForm(chosen: [4, 1]),
          tone: tone,
          hasTitleFocus: false,
        );
        final look = TodayLook.read('formHover', file: _file);

        expect(
          await _differencesUnderMouse(tester, name, look, tone: tone),
          isEmpty,
        );
      });
    }

    testWidgets('a marked day looks under the mouse as it does at rest, in '
        '${tone.code}', (tester) async {
      await pumpTaskForm(
        tester,
        form: routineNewForm(chosen: [4, 1]),
        tone: tone,
        hasTitleFocus: false,
      );
      // `formPick` measures this day marked, and the mouse changes nothing.
      final look = TodayLook.read('formPick', file: _file);

      expect(
        await _differencesUnderMouse(tester, 'weekday:4', look, tone: tone),
        isEmpty,
      );
    });

    testWidgets('parar de repetir under the mouse is the one of today, in '
        '${tone.code}', (tester) async {
      await pumpTaskForm(
        tester,
        form: routineForm('gym'),
        tone: tone,
        hasTitleFocus: false,
      );
      // By touch: the mouse of this test is the one that stops on the answer.
      await tester.tap(formPart('delete'));
      await tester.pumpAndSettle();
      // `formDeleteHover` has the colors that it has at rest. Its letters are
      // read there on the other of the two rows of a button that starts in the
      // middle of a pixel.
      final look = TodayLook.read('formDelete', file: _file);

      expect(
        await _differencesUnderMouse(tester, 'deleteStop', look, tone: tone),
        isEmpty,
      );
    });
  }
}
