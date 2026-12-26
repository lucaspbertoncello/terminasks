import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../pump/pump_choice_list.dart';
import '../../pump/pump_command_app.dart';
import '../../pump/pump_layers.dart';
import '../../pump/pump_task_form.dart';
import '../moment_acts.dart';
import '../recorded_sounds.dart';
import '../test_moments.dart';

/// The moments of the group `form` that are of a new task, in an order in which
/// each one begins where the one before it ended.
final MomentSteps newFormStepsInARow = {
  'formOpen': MomentStep(press('n')),
  'formMissingTitle': MomentStep(_enter),
  'formPriority': MomentStep(_changing(click(formPart('priority:2')))),
  'formPreset': MomentStep(_changing(click(formPart('preset:1')))),
  'formDayOpen': MomentStep(click(formPart('dayField'))),
  'formDayMonth': MomentStep(click(_inCalendar('next'))),
  'formDayChoose': MomentStep(
    click(_inCalendar('day:2026-12-30')),
    before: click(_inCalendar('previous')),
  ),
  'formDayArrow': MomentStep(pressKey(LogicalKeyboardKey.arrowRight)),
  'formCategoryOpen': MomentStep(click(formPart('categoryField'))),
  'formCategoryChoose': MomentStep(_changing(click(formPart('row:1')))),
  'formCategoryCreate': MomentStep(
    click(formPart('create')),
    before: inOrder([click(formPart('categoryField')), _write('Casa')]),
  ),
  'formCategoryRefused': const MomentStep(_createWithLongName),
  'formNoteOpen': MomentStep(click(formPart('noteField'))),
  'formNoteChoose': MomentStep(_changing(click(choiceAt(2)))),
  'formNoteCreate': MomentStep(
    _changing(click(formPart('create'))),
    before: click(formPart('noteField')),
  ),
  'formRepeat': MomentStep(_changing(click(formPart('repeat:every')))),
  'formWeekday': MomentStep(
    _changing(click(formPart('weekday:2'))),
    before: click(formPart('repeat:pick')),
  ),
  'formMissingDays': MomentStep(
    _enter,
    before: inOrder([
      // The weekday of the day of the form was already there.
      click(formPart('weekday:2')),
      click(formPart('weekday:4')),
      click(formEditable('titleField')),
      _write(_title),
    ]),
  ),
  'formCancel': MomentStep(pressKey(LogicalKeyboardKey.escape)),
  'formButton': MomentStep(click(newTaskButton)),
  'formCancelButton': MomentStep(click(formPart('cancel'))),
  'formCreate': MomentStep(_enter, before: _writeNew()),
  'formCreateExtreme': MomentStep(
    _enter,
    before: _writeNew(choosing: 'priority:3'),
  ),
  'formCreateFixed': MomentStep(
    _enter,
    before: _writeNew(choosing: 'repeat:every'),
  ),
};

/// The moments of the group `form` that are of a task that exists, in an order
/// in which each one begins where the one before it ended.
final MomentSteps taskFormStepsInARow = {
  'formSaveExtremeAgain': MomentStep(_enter, before: openFormOf('essay')),
  'formSave': MomentStep(_enter, before: openFormOf('budget')),
  'formSaveExtreme': MomentStep(
    _enter,
    before: inOrder([
      openFormOf('budget'),
      click(formPart('priority:3')),
      click(formEditable('titleField')),
    ]),
  ),
  'formHourArrow': MomentStep(
    pressKey(LogicalKeyboardKey.arrowDown),
    before: inOrder([openFormOf('budget'), clearHour('startField')]),
  ),
  'formHourWrong': MomentStep(
    inOrder([_write('9999'), pressKey(LogicalKeyboardKey.tab)]),
    before: clearHour('startField'),
  ),
  'formHourTyped': MomentStep(
    _changing(
      inOrder([_write('930'), pressKey(LogicalKeyboardKey.tab)]),
      target: const TaskTarget('budget'),
    ),
    before: clearHour('startField'),
  ),
  'formHourList': MomentStep(
    click(formPart('time:10:00')),
    before: click(formEditable('startField')),
  ),
  'formDeleteAsk': MomentStep(click(formPart('delete'))),
  'formDeleteKeep': MomentStep(click(formPart('deleteKeep'))),
  'formDeleteYes': MomentStep(
    click(formPart('deleteConfirm')),
    before: click(formPart('delete')),
  ),
};

/// The moments of the group `form` that are of a day of a fixed task, each one
/// in an app of its own.
final MomentSteps fixedFormSteps = {
  'fixedSaveAll': _ofPlants(_enter),
  'fixedSaveOne': _ofPlants(click(formPart('onlyThisDay'))),
  'fixedDeleteDay': _ofPlants(
    click(formPart('deleteDay')),
    before: [click(formPart('delete'))],
  ),
  'fixedStop': _ofPlants(
    click(formPart('deleteStop')),
    before: [click(formPart('delete'))],
  ),
};

/// Opens the form of the task [id] by the keys, which leaves the focus on the
/// title.
MomentAct openFormOf(String id) => inOrder([goToTask(id), press('e')]);

/// Goes to the hour [field] of the form and leaves nothing written in it.
MomentAct clearHour(String field) {
  return inOrder([click(formEditable(field)), _write('')]);
}

const String _title = 'Ligar para o contador';

final MomentAct _enter = pressKey(LogicalKeyboardKey.enter);

MomentAct _write(String text) =>
    (tester) => writeText(tester, text);

/// Opens the form of a new task, chooses the part [choosing] of it when it is
/// given, and writes a title.
MomentAct _writeNew({String? choosing}) {
  return inOrder([
    press('n'),
    if (choosing != null) click(formPart(choosing)),
    click(formEditable('titleField')),
    _write(_title),
  ]);
}

/// The part [name] of the calendar of the form: the week has days too.
Finder _inCalendar(String name) {
  return find.descendant(of: formPart('calendar'), matching: formPart(name));
}

/// Does [act], which is silent, and makes sure that the form of [target] took
/// it: a click that went astray would be silent too.
MomentAct _changing(
  MomentAct act, {
  TaskFormTarget target = const NewTaskTarget(),
}) {
  return (tester) async {
    final form = taskFormProvider(target);
    final before = tester.container().read(form);
    await act(tester);
    await waitUntilStill(tester);
    expect(tester.container().read(form), isNot(before));
  };
}

/// Creates a category whose name the field would have cut.
Future<void> _createWithLongName(WidgetTester tester) async {
  await tester
      .container()
      .read(taskFormProvider(const NewTaskTarget()).notifier)
      .createCategory('Uma categoria de nome comprido demais');
}

/// The moment of [act], with the form of a day of `plants` open, after
/// [before].
MomentStep _ofPlants(MomentAct act, {List<MomentAct> before = const []}) {
  return MomentStep(
    act,
    before: inOrder([openFormOf('plants@2026-12-24'), ...before]),
    open: _openRoutines,
  );
}

Future<void> _openRoutines(WidgetTester tester, RecordedSounds sounds) {
  return pumpCommandApp(tester, playSound: sounds.play);
}
