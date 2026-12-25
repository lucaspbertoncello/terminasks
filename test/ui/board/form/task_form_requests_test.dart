import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/routine_form_scene.dart';
import '../../../support/database/routine_tables.dart';

typedef _Request = ({
  String name,
  Future<Object> Function(TaskFormNotifier) ask,
  Object done,
  Object turnedDown,
  String notice,
});

final List<_Request> _requests = [
  (
    name: 'save',
    ask: (form) => form.save(),
    done: TaskFormOutcome.saved,
    turnedDown: TaskFormOutcome.refused,
    notice: 'salvo em todos',
  ),
  (
    name: 'saveOnlyThisDay',
    ask: (form) => form.saveOnlyThisDay(),
    done: TaskFormOutcome.saved,
    turnedDown: TaskFormOutcome.refused,
    notice: 'salvo só neste dia',
  ),
  (
    name: 'delete',
    ask: (form) => form.delete(),
    done: true,
    turnedDown: false,
    notice: 'removida só deste dia',
  ),
  (
    name: 'stopRepeating',
    ask: (form) => form.stopRepeating(),
    done: true,
    turnedDown: false,
    notice: 'a tarefa fixa parou de repetir',
  ),
];

void main() {
  for (final first in _requests) {
    test('a second ${first.name} is the same one, before and after it ends: a '
        'single write and a single notice', () async {
      final scene = await routineFormScene();

      final answer = first.ask(scene.form);
      expect(first.ask(scene.form), same(answer));
      expect(await answer, first.done);
      final saved = await routineTables(scene.board.database);
      expect(await first.ask(scene.form), first.done);

      expect(await routineTables(scene.board.database), saved);
      expect(scene.board.announced, [first.notice]);
    });

    for (final other in _requests.where((other) => other != first)) {
      test('${other.name} asked with ${first.name} under way is turned down at '
          'once: a single write and a single notice', () async {
        final alone = await routineFormScene();
        await first.ask(alone.form);
        final scene = await routineFormScene();
        final written = scene.state;

        var isFirstDone = false;
        final answer = first.ask(scene.form).whenComplete(() {
          isFirstDone = true;
        });
        expect(await other.ask(scene.form), other.turnedDown);
        expect(isFirstDone, isFalse);
        expect(await answer, first.done);

        expect(await _tablesOf(scene), await _tablesOf(alone));
        expect(scene.state, written);
        expect(scene.board.announced, [first.notice]);
      });
    }
  }

  test('a save turned down does not even say what is missing', () async {
    final scene = await routineFormScene();
    final stopped = scene.form.stopRepeating();
    scene.form.setTitle('');

    expect(await scene.form.save(), TaskFormOutcome.refused);

    expect(scene.state.isTitleMissing, isFalse);
    expect(await stopped, isTrue);
  });
}

/// The rows of the routines and the tasks, without the ids, which are never the
/// same for what is born.
Future<Object> _tablesOf(FormScene scene) async {
  final tables = await routineTables(scene.board.database);
  return {
    for (final MapEntry(key: name, value: rows) in tables.entries)
      name: [
        for (final row in rows)
          {
            for (final MapEntry(:key, :value) in row.entries)
              if (key != 'id' && key != 'routine_version_id') key: value,
          },
      ],
  };
}
