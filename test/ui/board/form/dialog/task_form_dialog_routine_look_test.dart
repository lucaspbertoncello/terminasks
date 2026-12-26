import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

import '../../../../support/look/look_differences.dart';
import '../../../../support/look/routine_form_look.dart';
import '../../../../support/look/routine_scene.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

bool _isOfForm(String path) => path == 'form' || path.startsWith('form/');

/// One state of the form that was measured.
typedef _State = ({
  String name,
  TaskFormState Function() form,
  bool hasTitleFocus,
  Size size,
});

_State _state(
  String name,
  TaskFormState Function() form, {
  bool hasTitleFocus = true,
  Size size = const Size(1920, 1080),
}) {
  return (name: name, form: form, hasTitleFocus: hasTitleFocus, size: size);
}

/// What differs in the form from the one of today in [state].
Future<List<String>> _differences(
  WidgetTester tester,
  String state, {
  required Tone tone,
}) {
  return lookDifferences(
    tester,
    TodayLook.read(state, file: 'routine_look.json'),
    tone: tone,
    covers: (path) => _isOfForm(path) && isFormPartOfToday(state, path),
    shiftOf: (path) => formShiftFromToday(state, path),
    lettersDownOf: (path) => formLettersDown(state, path),
  );
}

Future<void> _pump(
  WidgetTester tester,
  TaskFormState form, {
  required Tone tone,
  bool hasTitleFocus = true,
  Size size = const Size(1920, 1080),
}) async {
  await pumpTaskForm(
    tester,
    form: form,
    tone: tone,
    hasTitleFocus: hasTitleFocus,
    physicalSize: size,
    categories: routineScene().categories,
  );
}

final List<_State> _states = [
  _state('formNew', routineNewForm),
  _state(
    'formPick',
    () => routineNewForm(chosen: [4, 1]),
    hasTitleFocus: false,
  ),
  _state(
    'formPickSmallest',
    () => routineNewForm(chosen: [4]),
    hasTitleFocus: false,
    size: const Size(980, 640),
  ),
  _state('form', () => routineForm('plants')),
  _state('formPast', () => routineForm('plants', day: Day(2026, 12, 23))),
  _state(
    'formChanged',
    () =>
        routineForm('plants')
            .copyWith(repetition: Repetition.of(Weekdays.everyDay)),
    hasTitleFocus: false,
  ),
];

void main() {
  for (final tone in Tone.values) {
    for (final state in _states) {
      testWidgets('${state.name} is the one of today, in ${tone.code}', (
        tester,
      ) async {
        await _pump(
          tester,
          state.form(),
          tone: tone,
          hasTitleFocus: state.hasTitleFocus,
          size: state.size,
        );

        expect(await _differences(tester, state.name, tone: tone), isEmpty);
      });
    }

    testWidgets('formDelete is the one of today, in ${tone.code}', (
      tester,
    ) async {
      await _pump(tester, routineForm('gym'), tone: tone, hasTitleFocus: false);
      await tester.tap(formPart('delete'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      expect(await _differences(tester, 'formDelete', tone: tone), isEmpty);
    });
  }
}
