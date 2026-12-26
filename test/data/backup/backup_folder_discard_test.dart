import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/hold_file.dart';

const String _database = 'terminasks.sqlite';

void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  /// Leaves a file with each of these endings beside the database.
  void leave(List<String> endings) {
    for (final ending in endings) {
      place.beside(ending).writeAsStringSync('anything');
    }
  }

  test('takes away what was prepared, and what was being checked', () async {
    leave(['', '-journal', '.parcial', '.conferindo', '.conferindo-journal']);

    await place.folder.discard();

    expect(place.dataNames, unorderedEquals([_database, '$_database-journal']));
  });

  test('without a database, keeps what ends the swap', () async {
    leave(['.parcial', '.conferindo', '.conferindo-journal']);

    await place.folder.discard();

    expect(place.dataNames, ['$_database.parcial']);
  });

  test('with nothing there, does nothing', () async {
    await place.folder.discard();

    expect(place.dataNames, isEmpty);
  });

  test('leaves what another program holds, and says nothing', () async {
    leave(['', '.parcial', '.conferindo']);
    holdFile(place.beside('.parcial'));

    await place.folder.discard();

    expect(place.dataNames, unorderedEquals([_database, '$_database.parcial']));
  }, skip: onlyWindowsHolds);
}
