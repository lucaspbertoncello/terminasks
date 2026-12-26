import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/tasks/sample_task.dart';

final Day _friday = Day(2026, 12, 25);

/// The form of a task that goes from [start] to [end].
Future<FormScene> _sceneFrom(ClockTime? start, ClockTime end) {
  final Task task = sampleTask().copyWith(startTime: () => start, endTime: end);
  return FormScene.of([task], target: const TaskTarget('t1'));
}

void main() {
  test('each field takes what it is given, and nothing else moves', () async {
    final scene = await FormScene.of([]);
    final opened = scene.state;
    final category = scene.categories.last;

    scene.form
      ..setTitle(' Podar ')
      ..setDescription('A alta.')
      ..setDay(_friday)
      ..setEnd(ClockTime(20, 0))
      ..setPriority(TaskPriority.extreme)
      ..setCategory(category);

    expect(
      scene.state,
      opened.copyWith(
        title: ' Podar ',
        description: 'A alta.',
        day: _friday,
        end: ClockTime(20, 0),
        priority: TaskPriority.extreme,
        category: () => category,
      ),
    );

    scene.form.setCategory(null);
    expect(scene.state.category, isNull);
  });

  test('the start takes the end along, keeping the block that was '
      'held', () async {
    final scene = await FormScene.of([]);
    scene.form
      ..setStart(ClockTime(14, 0))
      ..setEnd(ClockTime(15, 30))
      ..holdBlock();

    scene.form.setStart(ClockTime(16, 0));
    expect(scene.state.start, ClockTime(16, 0));
    expect(scene.state.end, ClockTime(17, 30));

    scene.form.setStart(ClockTime(23, 0));
    expect(scene.state.end, ClockTime(23, 59));

    scene.form.setStart(ClockTime(9, 0));
    expect(scene.state.end, ClockTime(10, 30));
  });

  test('with no block held, the one it opened with counts', () async {
    final scene = await _sceneFrom(ClockTime(9, 0), ClockTime(9, 45));

    scene.form
      ..setEnd(ClockTime(12, 0))
      ..setStart(ClockTime(14, 0));

    expect(scene.state.end, ClockTime(14, 45));
  });

  test('an end before the start is held as 60 min', () async {
    final scene = await _sceneFrom(ClockTime(9, 0), ClockTime(9, 45));

    scene.form
      ..setEnd(ClockTime(8, 0))
      ..holdBlock()
      ..setStart(ClockTime(14, 0));

    expect(scene.state.end, ClockTime(15, 0));
  });

  test('a form that opens with no start holds 60 min', () async {
    final scene = await _sceneFrom(null, ClockTime(18, 0));

    scene.form.setStart(ClockTime(14, 0));

    expect(scene.state.end, ClockTime(15, 0));
  });

  test('a preset fills the two hours, and is the one that is lit until they '
      'change', () async {
    final scene = await FormScene.of([]);
    expect(scene.state.preset, DayPreset.any);

    scene.form.choosePreset(DayPreset.office);
    expect(scene.state.start, ClockTime(9, 0));
    expect(scene.state.end, ClockTime(17, 0));
    expect(scene.state.preset, DayPreset.office);

    scene.form.setEnd(ClockTime(17, 30));
    expect(scene.state.preset, isNull);
  });

  test('only a change of the title takes its error away', () async {
    final scene = await FormScene.of([]);
    await scene.form.save();

    scene.form.setDescription('A alta.');
    expect(scene.state.isTitleMissing, isTrue);

    scene.form.setTitle('P');
    expect(scene.state.isTitleMissing, isFalse);
  });

  for (final (name, change) in <(String, void Function(TaskFormChanges))>[
    ('the title', (form) => form.setTitle('Podar')),
    ('the description', (form) => form.setDescription('A alta.')),
    ('the day', (form) => form.setDay(_friday)),
    ('the start', (form) => form.setStart(ClockTime(14, 0))),
    ('the end', (form) => form.setEnd(ClockTime(14, 0))),
    ('a preset', (form) => form.choosePreset(DayPreset.morning)),
    ('the priority', (form) => form.setPriority(TaskPriority.low)),
    ('the category', (form) => form.setCategory(null)),
  ]) {
    test('a change of $name takes the failure away', () async {
      final scene = await FormScene.of([
        sampleTask(),
      ], target: const TaskTarget('t1'));
      await refuseWrites(scene.board.database, 'tasks');
      await scene.form.save();
      expect(scene.state.failure, isNotNull);

      change(scene.form);

      expect(scene.state.failure, isNull);
    });
  }
}
