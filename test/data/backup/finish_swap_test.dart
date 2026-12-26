import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/backup_swap.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/hold_file.dart';
import '../../support/backup/titled_data.dart';

const String _database = 'terminasks.sqlite';

void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  /// Leaves a file with each of these endings beside the database, which is
  /// the one that has none.
  void leave(List<String> endings) {
    for (final ending in endings) {
      place.beside(ending).writeAsStringSync('$_database$ending');
    }
  }

  test('ends a swap that lost its database, and tells so', () async {
    await saveData(place.beside('.parcial'), title: newTitle);
    leave(['.conferindo']);

    expect(await finishSwap(place.database), isTrue);

    expect(place.dataNames, [_database]);
    expect(titlesIn(place.database), {newTitle});
  });

  test('a swap that did not begin is given up', () async {
    leave(['', '-journal', '.parcial', '.conferindo', '.conferindo-journal']);

    expect(await finishSwap(place.database), isFalse);

    expect(place.dataNames, unorderedEquals([_database, '$_database-journal']));
    expect(place.database.readAsStringSync(), _database);
  });

  test('with nothing to end, says so and creates nothing', () async {
    expect(await finishSwap(place.database), isFalse);
    expect(place.dataNames, isEmpty);

    leave(['']);
    expect(await finishSwap(place.database), isFalse);
    expect(place.dataNames, [_database]);
  });

  test('with no folder yet, says so', () async {
    final file = File('${place.database.parent.path}/new/$_database');

    expect(await finishSwap(file), isFalse);

    expect(place.dataNames, isEmpty);
  });

  for (final (what, ending) in [
    ('the copy', '.parcial'),
    ('the journal that was left', '-journal'),
  ]) {
    test('waits for a program that holds $what for an instant', () async {
      const aside = '2026-12-24-143600-antes-de-restaurar.sqlite';
      await saveData(place.beside('.parcial'), title: newTitle);
      leave(['-journal']);
      place.leave([aside]);
      holdForAnInstant(place.beside(ending));

      expect(await finishSwap(place.database), isTrue);

      expect(place.dataNames, unorderedEquals([_database, 'copias']));
      expect(titlesIn(place.database), {newTitle});
      expect(place.names, unorderedEquals([aside, '$aside-journal']));
    }, skip: onlyWindowsHolds);
  }

  group('on Windows, while another program holds', skip: onlyWindowsHolds, () {
    void hold(String ending) => holdFile(place.beside(ending));

    test('what was given up, it stays for the next time', () async {
      leave(['', '.parcial', '.conferindo']);
      hold('.parcial');
      hold('.conferindo');

      expect(await finishSwap(place.database), isFalse);

      expect(
        place.dataNames,
        unorderedEquals([
          _database,
          '$_database.parcial',
          '$_database.conferindo',
        ]),
      );
    });

    test('the copy that has to enter, it is an error', () async {
      leave(['.parcial']);
      hold('.parcial');

      await expectLater(
        finishSwap(place.database),
        throwsA(
          isA<FileSystemException>().having(
            (error) => error.osError?.errorCode,
            'code',
            32,
          ),
        ),
      );

      expect(place.dataNames, ['$_database.parcial']);
    });

    test('the journal that was left, the copy waits for it', () async {
      leave(['.parcial', '-journal']);
      hold('-journal');

      await expectLater(
        finishSwap(place.database),
        throwsA(isA<FileSystemException>()),
      );

      expect(
        place.dataNames,
        unorderedEquals(['$_database.parcial', '$_database-journal']),
      );
    });
  });
}
