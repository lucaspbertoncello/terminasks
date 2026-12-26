import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/hold_file.dart';
import '../../support/backup/hot_journal.dart';
import '../../support/backup/is_restore_failure.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';
import '../../support/oracle/measured_moment.dart';

const String _database = 'terminasks.sqlite';
const String _aside = '2026-12-24-143600-antes-de-restaurar.sqlite';

void main() {
  late CopiesPlace place;

  setUp(() async {
    place = CopiesPlace();
    await saveData(place.beside('.parcial'), title: newTitle);
  });

  Future<void> expectRefused(RestoreProblem problem) {
    return expectLater(
      place.folder.swap(measuredMoment),
      throwsA(isRestoreFailure(problem)),
    );
  }

  test('puts the prepared copy in the place of the database, which goes to '
      'the copies', () async {
    await saveData(place.database);

    await place.folder.swap(measuredMoment);

    expect(place.dataNames, unorderedEquals([_database, 'copias']));
    expect(titlesIn(place.database), {newTitle});
    expect(place.names, [_aside]);
    expect(titlesIn(place.file(_aside)), {oldTitle});
  });

  test('the journal goes with the database that it is of', () async {
    await leaveHotJournal(place.database);

    await place.folder.swap(measuredMoment);

    expect(place.dataNames, unorderedEquals([_database, 'copias']));
    expect(titlesIn(place.database), {newTitle});
    expect(place.names, unorderedEquals([_aside, '$_aside-journal']));
    expect(titlesIn(place.file(_aside)), {oldTitle});
  });

  test('a broken database goes to the copies as it is', () async {
    place.database.writeAsStringSync('not a database');

    await place.folder.swap(measuredMoment);

    expect(titlesIn(place.database), {newTitle});
    expect(place.file(_aside).readAsStringSync(), 'not a database');
  });

  test('keeps the database that another restore of the same second put '
      'aside', () async {
    await saveData(place.database);
    place.leave([_aside]);

    await place.folder.swap(measuredMoment);

    const next = '2026-12-24-143601-antes-de-restaurar.sqlite';
    expect(place.names, unorderedEquals([_aside, next]));
    expect(place.file(_aside).readAsStringSync(), _aside);
    expect(titlesIn(place.file(next)), {oldTitle});
  });

  test('with nothing prepared, does not touch the database', () async {
    await saveData(place.database);
    place.beside('.parcial').deleteSync();

    await expectRefused(RestoreProblem.gone);

    expect(place.dataNames, [_database]);
    expect(titlesIn(place.database), {oldTitle});
  });

  test('a file in the place of the folder of the copies is a problem of the '
      'folder', () async {
    await saveData(place.database);
    File(place.copies.path).writeAsStringSync('not a folder');

    await expectRefused(RestoreProblem.folder);

    expect(titlesIn(place.database), {oldTitle});
    expect(place.beside('.parcial').existsSync(), isTrue);
  });

  for (final (what, ending) in [
    ('the database', ''),
    ('its journal', '-journal'),
    ('the copy', '.parcial'),
  ]) {
    test('waits for a program that holds $what for an instant', () async {
      await leaveHotJournal(place.database);
      holdForAnInstant(place.beside(ending));

      await place.folder.swap(measuredMoment);

      expect(titlesIn(place.database), {newTitle});
      expect(titlesIn(place.file(_aside)), {oldTitle});
    }, skip: onlyWindowsHolds);
  }

  test('while another program holds the database, nothing moves', () async {
    await saveData(place.database);
    holdFile(place.database);

    await expectRefused(RestoreProblem.inUse);

    expect(place.names, isEmpty);
    expect(titlesIn(place.database), {oldTitle});
    expect(titlesIn(place.beside('.parcial')), {newTitle});
  }, skip: onlyWindowsHolds);

  test('while another program holds the copy, the app opens with what it '
      'had', () async {
    await saveData(place.database);
    holdFile(place.beside('.parcial'));

    await expectRefused(RestoreProblem.inUse);

    expect(place.names, isEmpty);
    expect(await startWith(place.database), isA<StartupReady>());
    expect(titlesIn(place.database), {oldTitle});
    expect(place.beside('.parcial').existsSync(), isTrue);
  }, skip: onlyWindowsHolds);

  group('with no database in the place', () {
    test('the copy takes it whole, by the journal that was left', () async {
      await leaveHotJournal(place.database);
      place.database.deleteSync();

      await place.folder.swap(measuredMoment);

      expect(place.dataNames, [_database]);
      expect(titlesIn(place.database), {newTitle});
    });

    test('the journal that was left goes to the last one put '
        'aside', () async {
      await leaveHotJournal(place.database);
      const older = '2026-12-23-094000-antes-de-restaurar.sqlite';
      const common = '2026-12-25-081200.sqlite';
      place.leave([older, common]);
      place.database.renameSync(place.file(_aside).path);

      await place.folder.swap(measuredMoment);

      expect(titlesIn(place.database), {newTitle});
      expect(
        place.names,
        unorderedEquals([older, common, _aside, '$_aside-journal']),
      );
      expect(titlesIn(place.file(_aside)), {oldTitle});
    });

    test('a journal that is of no copy does not take the place of the one of '
        'the last put aside', () async {
      await leaveHotJournal(place.database);
      place.database.deleteSync();
      place.copies.createSync();
      await leaveHotJournal(place.file(_aside));
      journalBeside(place.database).writeAsStringSync('of nobody');

      await place.folder.swap(measuredMoment);

      expect(place.dataNames, unorderedEquals([_database, 'copias']));
      expect(titlesIn(place.file(_aside)), {oldTitle});
    });
  });
}
