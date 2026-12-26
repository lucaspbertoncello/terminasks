import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/hold_file.dart';
import '../../support/backup/hot_journal.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';

const String _database = 'terminasks.sqlite';
const String _aside = 'copias/2026-12-24-143600-antes-de-restaurar.sqlite';

/// What a file has when the light goes out.
enum _Has {
  /// The data of before the restore.
  old,

  /// The same, in the middle of a change: only its journal undoes it.
  cut,

  /// The journal of [cut].
  journal,

  /// The copy to restore.
  copy,

  /// The first half of the copy, or of a journal.
  half,
}

/// Each point of a restore in which the light may go out: the files it leaves,
/// and the title that the app opens with.
const Map<String, (Map<String, _Has>, String)> _points = {
  'while the copy is written': (
    {_database: _Has.old, '$_database.conferindo': _Has.half},
    oldTitle,
  ),
  'while the journal of the copy is written': (
    {
      _database: _Has.old,
      '$_database.conferindo': _Has.cut,
      '$_database.conferindo-journal': _Has.half,
    },
    oldTitle,
  ),
  'before the copy is checked': (
    {_database: _Has.old, '$_database.conferindo': _Has.copy},
    oldTitle,
  ),
  'once the copy is ready': (
    {_database: _Has.old, '$_database.parcial': _Has.copy},
    oldTitle,
  ),
  'once it is ready, beside data in the middle of a change': (
    {
      _database: _Has.cut,
      '$_database-journal': _Has.journal,
      '$_database.parcial': _Has.copy,
    },
    oldTitle,
  ),
  'once the database is aside': (
    {_aside: _Has.old, '$_database.parcial': _Has.copy},
    newTitle,
  ),
  'once the database is aside, and its journal is not': (
    {
      _aside: _Has.cut,
      '$_database-journal': _Has.journal,
      '$_database.parcial': _Has.copy,
    },
    newTitle,
  ),
  'once the database and its journal are aside': (
    {
      _aside: _Has.cut,
      '$_aside-journal': _Has.journal,
      '$_database.parcial': _Has.copy,
    },
    newTitle,
  ),
  'once the copy is in the place': (
    {_aside: _Has.old, _database: _Has.copy},
    newTitle,
  ),
  'while another copy is written, with a swap to end': (
    {
      _aside: _Has.old,
      '$_database.parcial': _Has.copy,
      '$_database.conferindo': _Has.half,
    },
    newTitle,
  ),
};

void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  File file(String name) => File('${place.database.parent.path}/$name');

  for (final MapEntry(key: point, value: (files, title)) in _points.entries) {
    test('the light goes out $point: opens with "$title"', () async {
      await _leave(files, file);

      expect(await titlesAtStartup(place.database), {title});

      final hasAside = files.containsKey(_aside);
      expect(
        place.dataNames,
        unorderedEquals([_database, if (hasAside) 'copias']),
      );
      if (hasAside) {
        expect(titlesIn(file(_aside)), {oldTitle});
      }
    });
  }

  test('a swap that cannot be ended does not begin an empty database, and is '
      'ended when it can', () async {
    await _leave({'$_database.parcial': _Has.copy}, file);
    final release = holdFile(file('$_database.parcial'));

    final failed = await startWith(place.database);
    await release();

    expect(failed, isA<StartupFailed>());
    expect(
      (failed as StartupFailed).reason,
      'não consegui abrir a pasta ou o arquivo',
    );
    expect(place.dataNames, ['$_database.parcial']);
    expect(await titlesAtStartup(place.database), {newTitle});
  }, skip: onlyWindowsHolds);
}

/// Leaves each of [files] with what it has, where [file] says.
Future<void> _leave(
  Map<String, _Has> files,
  File Function(String name) file,
) async {
  final folder = CopiesPlace();
  final cut = folder.file('cut');
  final copy = folder.file('copy');
  folder.copies.createSync();
  await leaveHotJournal(cut);
  await saveData(copy, title: newTitle);
  final old = folder.file('old');
  await saveData(old);
  for (final MapEntry(key: name, value: has) in files.entries) {
    final bytes = switch (has) {
      _Has.old => old.readAsBytesSync(),
      _Has.cut => cut.readAsBytesSync(),
      _Has.journal => journalBeside(cut).readAsBytesSync(),
      _Has.copy => copy.readAsBytesSync(),
      _Has.half => copy.readAsBytesSync().sublist(0, copy.lengthSync() ~/ 2),
    };
    file(name)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }
}
