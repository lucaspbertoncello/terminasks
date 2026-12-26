import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/backup_folder.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/hot_journal.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';
import '../../support/backup/watch_renames.dart';
import '../../support/oracle/measured_moment.dart';

/// What stops a swap in the middle, as nothing of the app could.
final class _PowerCut extends Error {}

/// How far each swap goes before the light goes out, and what the app opens
/// with after that. The swaps have a journal to take along.
///
/// The ones that go back found the copy in use, as the third change of name.
const List<({int renames, bool goesBack, String opensWith})> _cuts = [
  (renames: 0, goesBack: false, opensWith: oldTitle),
  (renames: 1, goesBack: false, opensWith: newTitle),
  (renames: 2, goesBack: false, opensWith: newTitle),
  (renames: 3, goesBack: false, opensWith: newTitle),
  (renames: 2, goesBack: true, opensWith: newTitle),
  (renames: 3, goesBack: true, opensWith: newTitle),
  (renames: 4, goesBack: true, opensWith: oldTitle),
];

void main() {
  for (final (:renames, :goesBack, :opensWith) in _cuts) {
    final swap = goesBack ? 'a swap that goes back' : 'a swap';
    test('the light goes out after $renames changes of name of $swap: opens '
        'with "$opensWith", and the data of before are there', () async {
      final place = CopiesPlace();
      await leaveHotJournal(place.database);
      await saveData(place.beside('.parcial'), title: newTitle);

      await _swapUntil(place, renames: renames, goesBack: goesBack);

      expect(await titlesAtStartup(place.database), {opensWith});
      expect(place.beside('.parcial').existsSync(), isFalse);
      final aside = [
        for (final copy in await place.folder.list())
          titlesIn(place.folder.fileOf(copy)),
      ];
      expect(aside, [
        if (opensWith == newTitle) {oldTitle},
      ]);
    });
  }
}

/// Swaps, and turns the computer off when one more than [renames] would be
/// made.
Future<void> _swapUntil(
  CopiesPlace place, {
  required int renames,
  required bool goesBack,
}) async {
  var made = 0;
  try {
    await watchRenames(
      () =>
          BackupFolder(database: File(place.database.path))
              .swap(measuredMoment),
      beforeRename: (from, _) {
        if (goesBack && from.endsWith('.parcial')) {
          throw FileSystemException('refused', from);
        }
        if (made == renames) {
          throw _PowerCut();
        }
        made++;
      },
    );
  } on Object {
    // Whatever it said, nobody was there to hear.
  }
  expect(made, renames, reason: 'how far the swap went');
}
