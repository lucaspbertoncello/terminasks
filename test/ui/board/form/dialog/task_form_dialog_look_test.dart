import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/look/look_differences.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/pump/pump_task_form.dart';

bool _isOfForm(String path) => path == 'form' || path.startsWith('form/');

void main() {
  for (final tone in Tone.values) {
    for (final (state, form, missing) in [
      ('formNew', newForm, false),
      ('formEdit', essayForm, false),
      ('formDelete', essayForm, false),
      ('formMissingTitle', newForm, true),
      ('formNote', notedForm, false),
      ('pickNoteNew', creatingForm, false),
    ]) {
      testWidgets('$state is the one of today, in ${tone.code}', (
        tester,
      ) async {
        final TaskFormState shown = missing
            ? form().copyWith(isTitleMissing: true)
            : form();
        await pumpTaskForm(
          tester,
          form: shown,
          tone: tone,
          // Neither was measured with the focus in the title.
          hasTitleFocus: state != 'formDelete' && state != 'pickNoteNew',
        );
        // Today's app was measured with the mouse resting here.
        if (state == 'formNote') {
          final mouse = await addMouse(tester);
          await mouse.moveTo(tester.getCenter(formPart('preset:0')));
          await tester.pumpAndSettle();
        }
        if (state == 'formDelete') {
          await tester.tap(formPart('delete'), kind: PointerDeviceKind.mouse);
          await tester.pumpAndSettle();
        }

        expect(
          await lookDifferences(
            tester,
            TodayLook.read(state),
            tone: tone,
            covers: _isOfForm,
          ),
          isEmpty,
        );
      });
    }

    for (final name in [
      'close',
      'dayField',
      'preset:0',
      'categoryField',
      'delete',
      'cancel',
      'submit',
    ]) {
      testWidgets('$name under the mouse is the one of today, '
          'in ${tone.code}', (tester) async {
        final look = TodayLook.read('formHover');
        final path = 'form/$name';
        // The other four presets were measured at rest.
        bool isUnder(String part) => part == path || part.startsWith('$path/');
        await pumpTaskForm(tester, form: essayForm(), tone: tone);

        await (await addMouse(tester)).moveTo(tester.getCenter(formPart(name)));
        await tester.pumpAndSettle();

        expect(
          await lookDifferences(tester, look, tone: tone, covers: isUnder),
          isEmpty,
        );
      });
    }
  }
}
