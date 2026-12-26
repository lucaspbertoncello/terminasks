import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/hold_file.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';

/// Whether the opening ended a swap that was cut in the middle.
void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  test('an opening like any other ended none', () async {
    await saveData(place.database);
    await saveData(place.beside('.parcial'), title: newTitle);

    final result = await startWith(place.database);

    expect(result, isA<StartupReady>());
    expect(result.hasEndedSwap, isFalse);
  });

  test('one that put the copy in the empty place tells so', () async {
    await saveData(place.beside('.parcial'), title: newTitle);

    final result = await startWith(place.database);

    expect(result, isA<StartupReady>());
    expect(result.hasEndedSwap, isTrue);
  });

  test('also when what it put there does not open', () async {
    place.beside('.parcial').writeAsStringSync('not a database');

    final result = await startWith(place.database);

    expect(result, isA<StartupFailed>());
    expect(result.hasEndedSwap, isTrue);
  });

  test('one that could not end the swap ended none', () async {
    await saveData(place.beside('.parcial'), title: newTitle);
    holdFile(place.beside('.parcial'));

    final result = await startWith(place.database);

    expect(result, isA<StartupFailed>());
    expect(result.hasEndedSwap, isFalse);
  }, skip: onlyWindowsHolds);
}
