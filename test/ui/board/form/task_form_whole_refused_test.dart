import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';

import '../../../support/database/refused_writes.dart';
import '../../../support/database/whole_routine_form.dart';
import '../../../support/routines/sample_part.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

void main() {
  test('with no title, or with no day to repeat on, nothing is '
      'saved', () async {
    final scene = await wholeRoutineForm();
    scene.form
      ..setTitle(' ')
      ..chooseRepetition(RepetitionKind.chosen)
      ..toggleWeekday(DateTime.thursday);

    expect(await scene.form.save(), TaskFormOutcome.titleMissing);
    scene.form.setTitle('Podar');
    expect(await scene.form.save(), TaskFormOutcome.daysMissing);

    expect(await readParts(scene.board.database), [samplePart()]);
  });

  for (final (name, act, refusal, done)
      in <(String, Future<Object> Function(TaskFormNotifier), Object, Object)>[
        (
          'save',
          (form) => form.save(),
          TaskFormOutcome.refused,
          TaskFormOutcome.saved,
        ),
        ('stopRepeating', (form) => form.stopRepeating(), false, true),
      ]) {
    test('a refused $name leaves the form as it was, with the reason, and may '
        'be asked again', () async {
      final scene = await wholeRoutineForm();
      scene.form.setTitle('Podar');
      final written = scene.state;
      await refuseWrites(scene.board.database, 'routines');

      expect(await act(scene.form), refusal);
      expect(scene.state, written.copyWith(failure: () => _refused));
      expect(await readParts(scene.board.database), [samplePart()]);

      await acceptWrites(scene.board.database);
      expect(await act(scene.form), done);
    });
  }
}
