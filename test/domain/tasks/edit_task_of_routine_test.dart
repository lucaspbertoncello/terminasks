import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/edit_task.dart';

import '../../support/oracle/oracle_saves.dart';

void main() {
  for (final save in oracleSaves(OracleSaveAction.onlyThisDay)) {
    test('changes the day of a routine as today app: ${save.name}', () {
      final open = save.open;
      if (open == null) {
        fail('No task is open');
      }
      final expected = save.after.tasks.singleWhere(
        (saved) => saved.task.id == open.id,
      );

      expect(editTask(open, save.draft, today: save.today), expected.task);
    });
  }
}
