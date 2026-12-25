import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

import '../../../../support/look/look_differences.dart';
import '../../../../support/look/routine_scene.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

const String _file = 'routine_look.json';

bool _isOfForm(String path) => path == 'form' || path.startsWith('form/');

// What the question of a fixed task hides or measures in another way.
const Set<String> _notWhileAsking = {
  'form/cancel',
  'form/onlyThisDay',
  'form/submit',
  'form/deleteConfirm',
  'form/deleteQuestion',
};

/// One state of the form that was measured.
typedef _State = ({
  String name,
  TaskFormState Function() form,
  bool hasTitleFocus,
  Size size,
  bool Function(String path) covers,
  Offset Function(String path)? shiftOf,
});

_State _state(
  String name,
  TaskFormState Function() form, {
  bool hasTitleFocus = true,
  Size size = const Size(1920, 1080),
  bool Function(String path) covers = _isOfForm,
  Offset Function(String path)? shiftOf,
}) {
  return (
    name: name,
    form: form,
    hasTitleFocus: hasTitleFocus,
    size: size,
    covers: covers,
    shiftOf: shiftOf,
  );
}

/// Today's `cancelar` is where three buttons of whole width leave it.
Offset _cancelOnePixelLeft(String path) {
  return path == 'form/cancel' ? const Offset(-1, 0) : Offset.zero;
}

/// Our main button is 62 px narrower than today's on a day that passed.
Offset _pastShift(String path) {
  return path == 'form/cancel' || path == 'form/onlyThisDay'
      ? const Offset(62, 0)
      : Offset.zero;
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
  _state('form', () => routineForm('plants'), shiftOf: _cancelOnePixelLeft),
  _state(
    'formPast',
    () => routineForm('plants', day: Day(2026, 12, 23)),
    covers: (path) => _isOfForm(path) && path != 'form/submit',
    shiftOf: _pastShift,
  ),
  _state(
    'formChanged',
    () =>
        routineForm('plants')
            .copyWith(repetition: Repetition.of(Weekdays.everyDay)),
    hasTitleFocus: false,
    shiftOf: _cancelOnePixelLeft,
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

        expect(
          await lookDifferences(
            tester,
            TodayLook.read(state.name, file: _file),
            tone: tone,
            covers: state.covers,
            shiftOf: state.shiftOf,
          ),
          isEmpty,
        );
      });
    }

    testWidgets('formDelete is the one of today, in ${tone.code}', (
      tester,
    ) async {
      await _pump(tester, routineForm('gym'), tone: tone, hasTitleFocus: false);
      await tester.tap(formPart('delete'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      expect(
        await lookDifferences(
          tester,
          TodayLook.read('formDelete', file: _file),
          tone: tone,
          covers: (path) => _isOfForm(path) && !_notWhileAsking.contains(path),
        ),
        isEmpty,
      );
    });
  }
}
