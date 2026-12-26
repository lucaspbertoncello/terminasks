import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/sample_task.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

Future<FormScene> _openEdited() {
  return FormScene.of([sampleTask()], target: const TaskTarget('t1'));
}

void main() {
  test('a task is saved even when the form closes before', () async {
    final scene = await _openEdited();
    scene.form.setTitle('Podar a roseira');

    final outcome = await scene.closeDuring(scene.form.save);

    expect(outcome, TaskFormOutcome.saved);
    expect((await scene.board.find('t1'))?.title, 'Podar a roseira');
    expect(scene.board.announced, isEmpty);
  });

  test('a task is deleted, and told, even when the form closes '
      'before', () async {
    final scene = await _openEdited();

    expect(await scene.closeDuring(scene.form.delete), isTrue);

    expect(await scene.board.find('t1'), isNull);
    expect(scene.board.toasts, ['tarefa excluída']);
  });

  test('a save refused once the form was let go gives no error, and is told on '
      'the status bar', () async {
    final scene = await _openEdited();
    await refuseWrites(scene.board.database, 'tasks');

    final outcome = await scene.closeDuring(scene.form.save);

    expect(outcome, TaskFormOutcome.refused);
    expect(scene.board.message?.text, _refused);
  });

  test('a form that opens again at once is still the one that shows the '
      'refusal', () async {
    final scene = await _openEdited();
    final container = scene.board.container;
    await refuseWrites(scene.board.database, 'tasks');

    final outcome = scene.form.save();
    scene.close();
    final screen = container.listen(
      taskFormProvider(const TaskTarget('t1')),
      (_, _) {},
    );
    await outcome;

    expect(screen.read().failure, _refused);
    expect(scene.board.message, isNull);
  });

  for (final (name, act, expected)
      in <(String, Future<Object> Function(TaskFormNotifier), Object)>[
        ('save', (form) => form.save(), TaskFormOutcome.refused),
        ('delete', (form) => form.delete(), false),
      ]) {
    testWidgets('a $name refused as the form closes is told on the status '
        'bar for 7 s', (tester) async {
      final scene = await pumpUntilDone(tester, _openEdited);
      await pumpUntilDone(
        tester,
        () => refuseWrites(scene.board.database, 'tasks'),
      );

      final result = await pumpUntilDone(tester, () {
        final ended = act(scene.form);
        scene.close();
        return ended;
      });

      expect(result, expected);
      expect(scene.board.message?.text, _refused);
      expect(scene.board.message?.kind, StatusMessageKind.failure);
      expect(scene.board.toasts, isEmpty);
      await tester.pump(const Duration(milliseconds: 6999));
      expect(scene.board.message, isNotNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(scene.board.message, isNull);
    });
  }
}
