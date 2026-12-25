import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/ui/board/actions/task_actions.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

/// More tasks than a database with no room to grow can take.
const int _tooMany = 200;

/// For another day: once saved, it would be told.
final TaskDraft _draft = draftOf(sampleTask(), day: Day(2026, 12, 28));

final List<(String, Future<WriteFailure?> Function(TaskActions))> _writes = [
  ('create', (actions) => actions.create(_draft)),
  ('edit', (actions) => actions.edit('t1', _draft)),
  ('remove', (actions) => actions.remove('t1')),
];

void _expectNothingTold(ActionsScene scene) {
  expect(scene.message, isNull);
  expect(scene.toasts, isEmpty);
  expect(scene.announced, isEmpty);
  expect(scene.container.read(dayPulseProvider), isNull);
}

void main() {
  for (final (name, act) in _writes) {
    test('$name gives the refusal of the database, and shows '
        'nothing', () async {
      final scene = await ActionsScene.of([sampleTask()]);
      await refuseWrites(scene.database, 'tasks');

      expect(await act(scene.actions), isWriteFailure(isDiskFull: false));

      expect(await scene.find('t1'), sampleTask());
      _expectNothingTold(scene);
    });

    test('$name does not hold the write after it when it is '
        'refused', () async {
      final scene = await ActionsScene.of([sampleTask()]);
      await refuseWrites(scene.database, 'tasks');
      await act(scene.actions);
      await acceptWrites(scene.database);

      expect(await scene.actions.remove('t1'), isNull);

      expect(await scene.find('t1'), isNull);
    });
  }

  test('a full disk is told apart from any other refusal', () async {
    final scene = await ActionsScene.of([]);
    await fillDisk(scene.database);
    final draft = draftOf(
      sampleTask(),
      description: 'a' * maxTaskDescriptionLength,
    );

    WriteFailure? failure;
    for (var count = 0; failure == null && count < _tooMany; count++) {
      failure = await scene.actions.create(draft);
    }

    expect(failure, isWriteFailure(isDiskFull: true));
  });

  // Reading comes before the write only in these two.
  for (final (name, act) in _writes.take(2)) {
    test('$name gives a reading that fails as a refusal, with its own error, '
        'and shows nothing', () async {
      final scene = await ActionsScene.of([sampleTask()]);
      await scene.breakReading();

      expect(await act(scene.actions), isWriteFailure(isDiskFull: false));

      _expectNothingTold(scene);
    });
  }
}
