import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/database/routine_tables.dart';
import '../../../support/database/whole_routine_scene.dart';
import '../../../support/fakes/answered_routines_repository.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_draft.dart';

typedef _Act = Future<WriteFailure?> Function(RoutineActions actions);

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

final _draft = sampleDraft(categoryId: 'c1');

final List<(String, _Act)> _acts = [
  (
    'saveWhole',
    (actions) => actions.saveWhole('r1', _draft, Weekdays.workdays),
  ),
  (
    'saveWhole with no repetition',
    (actions) => actions.saveWhole('r1', _draft, null),
  ),
  ('stopWhole', (actions) => actions.stopWhole('r1')),
];

void _expectNothingTold(ActionsScene scene) {
  expect(scene.message, isNull);
  expect(scene.toasts, isEmpty);
  expect(scene.announced, isEmpty);
}

void main() {
  for (final (name, act) in _acts) {
    test('$name gives the refusal of the database, saves nothing and says '
        'nothing', () async {
      final scene = await wholeRoutineScene();
      final before = await routineTables(scene.database);
      await refuseWrites(scene.database, 'routines');

      expect(
        await act(scene.routineActions),
        isWriteFailure(isDiskFull: false),
      );

      expect(await routineTables(scene.database), before);
      _expectNothingTold(scene);
    });
  }

  final over = [samplePart(untilDay: wholeYesterday)];
  final other = [samplePart(routineId: 'r0')];
  for (final (reason, parts) in [('is over', over), ('is gone', other)]) {
    for (final (name, act) in _acts) {
      test('$name of a routine that $reason saves nothing and says '
          'nothing', () async {
        final scene = await wholeRoutineScene(parts: parts);
        final before = await routineTables(scene.database);

        expect(await act(scene.routineActions), isNull);

        expect(await routineTables(scene.database), before);
        _expectNothingTold(scene);
      });
    }

    test('stopFromList of a routine that $reason is no refusal, and says '
        'nothing', () async {
      final scene = await wholeRoutineScene(parts: parts);
      final before = await routineTables(scene.database);

      expect(await scene.routineActions.stopFromList('r1'), isTrue);

      expect(await routineTables(scene.database), before);
      _expectNothingTold(scene);
    });
  }

  testWidgets('a refused stopFromList gives false, changes nothing and tells '
      'why on the status bar for 7 s', (tester) async {
    final scene = await pumpUntilDone(tester, wholeRoutineScene);
    final before = await pumpUntilDone(
      tester,
      () => routineTables(scene.database),
    );
    await pumpUntilDone(tester, () => refuseWrites(scene.database, 'routines'));

    final isStopped = await pumpUntilDone(
      tester,
      () => scene.routineActions.stopFromList('r1'),
    );

    expect(isStopped, isFalse);
    expect(
      await pumpUntilDone(tester, () => routineTables(scene.database)),
      before,
    );
    expect(scene.message?.text, _refused);
    expect(scene.message?.kind, StatusMessageKind.failure);
    expect(scene.toasts, isEmpty);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(scene.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });

  test('a stopFromList that ends after the app is gone says nothing', () async {
    late final ActionsScene scene;
    scene = await wholeRoutineScene(
      overrides: [
        answeredRoutinesRepository(
          parts: () async {
            scene.container.dispose();
            throw Exception('locked');
          },
        ),
      ],
    );

    expect(await scene.routineActions.stopFromList('r1'), isFalse);
    expect(scene.announced, isEmpty);
  });
}
