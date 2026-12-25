import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/database/routine_tables.dart';
import '../../../support/fakes/answered_routines_repository.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/tasks/sample_draft.dart';
import '../../../support/tasks/sample_task.dart';

typedef _Act = Future<WriteFailure?> Function(RoutineActions actions);

const String _todayId = 'r1@2026-12-24';

final _draft = sampleDraft(categoryId: 'c1');

Future<WriteFailure?> _saveAll(RoutineActions actions) {
  return actions.saveAll(_todayId, _draft, Weekdays.workdays);
}

Future<WriteFailure?> _endAll(RoutineActions actions) {
  return actions.saveAll(_todayId, _draft, null);
}

Future<WriteFailure?> _stop(RoutineActions actions) => actions.stop(_todayId);

final List<(String, _Act)> _writes = [
  ('create', (actions) => actions.create(_draft, Weekdays.everyDay)),
  ('repeat', (actions) => actions.repeat('t1', _draft, Weekdays.everyDay)),
  ('saveAll', _saveAll),
  ('saveAll with no repetition', _endAll),
  ('saveOnlyThisDay', (actions) => actions.saveOnlyThisDay(_todayId, _draft)),
  ('stop', _stop),
];

Future<ActionsScene> _sceneOf({Future<List<RoutinePart>> Function()? partsOf}) {
  return ActionsScene.of(
    [sampleTask()],
    parts: [samplePart()],
    categories: [waterCategory],
    overrides: [answeredRoutinesRepository(parts: partsOf)],
  );
}

void _expectNothingTold(ActionsScene scene) {
  expect(scene.message, isNull);
  expect(scene.toasts, isEmpty);
  expect(scene.announced, isEmpty);
}

void main() {
  for (final (name, act) in _writes) {
    final table = name == 'saveOnlyThisDay' ? 'tasks' : 'routines';

    test('$name gives the refusal of the database, saves nothing and says '
        'nothing', () async {
      final scene = await _sceneOf();
      final before = await routineTables(scene.database);
      await refuseWrites(scene.database, table);

      expect(
        await act(scene.routineActions),
        isWriteFailure(isDiskFull: false),
      );

      expect(await routineTables(scene.database), before);
      _expectNothingTold(scene);
    });
  }

  for (final (name, act) in [
    ('saveAll', _saveAll),
    ('saveAll with no repetition', _endAll),
    ('stop', _stop),
  ]) {
    test('$name gives a reading of the parts that fails as a refusal, with '
        'its own error', () async {
      final locked = Exception('locked');
      final scene = await _sceneOf(partsOf: () => Future.error(locked));

      final failure = await act(scene.routineActions);

      expect(failure?.cause, locked);
      expect(failure?.isDiskFull, isFalse);
      _expectNothingTold(scene);
    });
  }

  test('an action that ends after the app is gone says nothing', () async {
    final scene = await _sceneOf();
    final held = Completer<void>();
    final ahead = scene.database.transaction(() => held.future);
    final saved = scene.routineActions.create(_draft, Weekdays.everyDay);
    await pumpEventQueue();

    scene.container.dispose();
    held.complete();
    await ahead;

    expect(await saved, isNull);
    expect(scene.announced, isEmpty);
  });

  test('a change with no title is a mistake in the code', () async {
    final scene = await _sceneOf();
    final untitled = sampleDraft(title: ' ', categoryId: 'c1');
    final actions = scene.routineActions;

    for (final ask in [
      () => actions.create(untitled, Weekdays.everyDay),
      () => actions.saveOnlyThisDay(_todayId, untitled),
    ]) {
      await expectLater(ask(), throwsArgumentError);
    }
  });

  test('an ordinary task has no routine to change: it is a mistake in the '
      'code', () async {
    final scene = await _sceneOf();

    await expectLater(scene.routineActions.stop('t1'), throwsArgumentError);
  });
}
