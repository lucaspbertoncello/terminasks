import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/weekdays.dart';

import '../../support/database/open_in_background.dart';
import '../../support/database/sample_rows.dart';
import '../../support/database/save_parts.dart';
import '../../support/routines/sample_part.dart';

void main() {
  // A read inside of a transaction goes there another way than in memory.
  test(
    'in the background, a day of a routine gets its row and leaves',
    () async {
      final database = openInBackground();
      addTearDown(database.close);
      await insertRow(database, 'categories', {...categoryRow, 'id': 'c1'});
      final part = samplePart(weekdays: Weekdays.workdays);
      await saveParts(database, [part], now: () => savedMoment);
      final tasks = TasksRepository(database, now: () => laterMoment);
      final occurrence = occurrenceOf(part, Day(2026, 12, 24));
      final renamed = occurrence.copyWith(title: 'Podar');

      await tasks.save(renamed);
      expect(await tasks.find(occurrence.id), renamed);

      await tasks.delete(occurrence.id);
      // Gone, it stays gone.
      await tasks.save(renamed);
      expect(await tasks.find(occurrence.id), isNull);
      expect((await rowsOf(database, 'tasks')).single['removed'], 1);
    },
  );
}
