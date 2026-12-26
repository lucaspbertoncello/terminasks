import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/listed_backup.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/backups_state.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/restoring_container.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';
import '../../support/fakes/recorded_errors.dart';

const String _notData = 'isto não é um banco';
const String _brokenCopyText = 'esta cópia está estragada';

/// The data that the restore takes out of the way at the measured moment.
final BackupCopy _aside = copyNamed(
  '2026-12-24-143600-antes-de-restaurar.sqlite',
);

/// Data that do not open, with real files and no screen: what the panel of the
/// copies asks for over the screen that tells it.
void main() {
  late CopiesPlace place;
  late RecordedErrors errors;

  setUp(() async {
    place = CopiesPlace();
    errors = RecordedErrors();
    place.database.writeAsStringSync(_notData);
    place.copies.createSync();
    await saveData(place.file(copyOfToday.fileName), title: newTitle);
  });

  /// Opens the panel over what [result] shows, and restores [copy] from it.
  /// Gives the last that the panel knew.
  Future<BackupsState> restore(StartupResult result, BackupCopy copy) async {
    final container = restoringContainer(result, errors: errors);
    var last = BackupsState();
    container.listen(backupsProvider, (_, state) => last = state);
    final backups = container.read(backupsProvider.notifier);
    await backups.look();
    await backups.restore(copy, isWanted: () => true);
    return last;
  }

  test('a copy takes the place of a file that is not a database, which stays '
      'among the copies', () async {
    final failed = await startWith(place.database);
    expect(failed, isA<StartupFailed>());

    await restore(failed, copyOfToday);

    expect(errors.all, isEmpty);
    expect(await titlesAtStartup(place.database), {newTitle});
    final listed = listedBackups(
      onDisk: await place.folder.list(),
      inBucket: const [],
    );
    expect(
      [for (final line in listed) (line.copy, line.where)],
      [
        (_aside, 'antes de restaurar · só no computador'),
        (copyOfToday, 'só no computador'),
      ],
    );
    expect(place.file(_aside.fileName).readAsStringSync(), _notData);
  });

  test('what was put aside does not come back over the data that '
      'open', () async {
    await restore(await startWith(place.database), copyOfToday);

    final after = await restore(await startWith(place.database), _aside);

    expect(after.copyProblem, (copy: _aside, text: _brokenCopyText));
    expect(await titlesAtStartup(place.database), {newTitle});
    expect(place.file(_aside.fileName).readAsStringSync(), _notData);
  });

  test('a broken copy leaves the data that do not open as they '
      'were', () async {
    place.file(copyOfYesterday.fileName).writeAsStringSync(_notData);

    final after = await restore(
      await startWith(place.database),
      copyOfYesterday,
    );

    expect(after.copyProblem, (copy: copyOfYesterday, text: _brokenCopyText));
    expect(place.database.readAsStringSync(), _notData);
    expect(place.dataNames, unorderedEquals(['terminasks.sqlite', 'copias']));
  });
}
