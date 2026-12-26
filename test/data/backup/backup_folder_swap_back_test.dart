import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/backup/backup_swap.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/hold_file.dart';
import '../../support/backup/hot_journal.dart';
import '../../support/backup/is_restore_failure.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/watch_renames.dart';
import '../../support/oracle/measured_moment.dart';

const String _database = 'terminasks.sqlite';
const String _journal = '$_database-journal';
const String _prepared = '$_database.parcial';
const String _aside = '2026-12-24-143600-antes-de-restaurar.sqlite';

void main() {
  late CopiesPlace place;

  setUp(() async {
    place = CopiesPlace();
    await leaveHotJournal(place.database);
    await saveData(place.beside('.parcial'), title: newTitle);
  });

  /// Swaps while the system refuses a new name to each of [refused], the first
  /// one because the disk is full. Another program holds each of [held] when it
  /// is first asked to change, and then lets it go.
  Future<void> swapRefusing(
    List<String> refused, {
    Set<String> held = const {},
  }) {
    final holding = {...held};
    return watchRenames(
      () => expectLater(
        BackupFolder(database: File(place.database.path)).swap(measuredMoment),
        throwsA(isRestoreFailure(RestoreProblem.diskFull)),
      ),
      beforeRename: (from, _) {
        final index = refused.indexWhere(from.endsWith);
        if (index >= 0) {
          final code = index == 0 ? 112 : 1;
          throw FileSystemException('refused', from, OSError('', code));
        }
        if (holding.remove(p.basename(from))) {
          throw FileSystemException('held', from, const OSError('', 32));
        }
      },
    );
  }

  void expectAllBack() {
    expect(
      place.dataNames,
      unorderedEquals([_database, _journal, _prepared, 'copias']),
    );
    expect(place.names, isEmpty);
    expect(titlesIn(place.database), {oldTitle});
  }

  for (final (what, refused) in [
    ('the database', _database),
    ('its journal', _journal),
    ('the copy', _prepared),
  ]) {
    test('when $what does not move, everything goes back', () async {
      await swapRefusing([refused]);

      expectAllBack();
    });
  }

  test('what goes back waits for a program that holds it for an '
      'instant', () async {
    await swapRefusing([_prepared], held: {_aside, '$_aside-journal'});

    expectAllBack();
  }, skip: onlyWindowsHolds);

  for (final (what, refused, left) in [
    ('the database', _aside, [_journal, _prepared, 'copias']),
    ('its journal', '$_aside-journal', [_prepared, 'copias']),
  ]) {
    test('when the copy does not move and $what does not go back, the next '
        'opening ends the swap', () async {
      await swapRefusing([_prepared, refused]);

      expect(place.dataNames, unorderedEquals(left));

      expect(await finishSwap(place.database), isTrue);
      expect(titlesIn(place.database), {newTitle});
      expect(titlesIn(place.file(_aside)), {oldTitle});
    });
  }
}
