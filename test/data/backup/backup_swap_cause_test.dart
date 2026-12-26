import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/is_restore_failure.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/watch_renames.dart';
import '../../support/oracle/measured_moment.dart';

/// What the log has to have of a restore that was refused.
void main() {
  late CopiesPlace place;

  setUp(() async {
    place = CopiesPlace();
    await saveData(place.database);
  });

  test('a copy that is not there has the error of the disk behind it', () {
    return expectLater(
      place.folder.prepare(copyOfToday),
      throwsA(
        isRestoreFailure(
          RestoreProblem.gone,
          cause: isA<PathNotFoundException>(),
        ),
      ),
    );
  });

  test('a copy that is broken has no error behind it', () {
    place.leave([copyOfToday.fileName]);

    return expectLater(
      place.folder.prepare(copyOfToday),
      throwsA(isRestoreFailure(RestoreProblem.damaged, cause: isNull)),
    );
  });

  test('a swap that the system refused has the error of it, with its '
      'code', () async {
    await saveData(place.beside('.parcial'), title: newTitle);
    const refusal = FileSystemException('refused', '', OSError('', 112));

    await watchRenames(
      () => expectLater(
        BackupFolder(database: File(place.database.path)).swap(measuredMoment),
        throwsA(
          isRestoreFailure(RestoreProblem.diskFull, cause: same(refusal)),
        ),
      ),
      beforeRename: (_, _) => throw refusal,
    );
  });
}
