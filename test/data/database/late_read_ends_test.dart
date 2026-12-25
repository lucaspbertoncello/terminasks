import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/late_read_ends.dart';

import '../../support/database/open_in_background.dart';

/// Refuses the end of each read that has the database to itself.
final class _RefusedEnds extends QueryInterceptor {
  QueryExecutor? _read;

  @override
  QueryExecutor beginExclusive(QueryExecutor parent) {
    return _read = super.beginExclusive(parent);
  }

  @override
  Future<void> close(QueryExecutor inner) async {
    if (inner == _read) {
      throw StateError('refused');
    }
    await super.close(inner);
  }
}

void main() {
  test('a read that has the database to itself may end after the database '
      'closed', () async {
    final database = openInBackground();

    await database.exclusively(() async {
      await database.customSelect('SELECT 1').get();
      await database.close();
    });

    // An error that nobody waits for would fail the test here.
    await pumpEventQueue();
  });

  test('one that cannot end with the database open is still told', () async {
    final database = AppDatabase(
      NativeDatabase.memory()
          .interceptWith(_RefusedEnds())
          .interceptWith(LateReadEnds()),
    );
    addTearDown(database.close);
    final errors = <Object>[];

    await runZonedGuarded(
      () => database.exclusively(() async {}),
      (error, _) => errors.add(error),
    );
    await pumpEventQueue();

    expect(errors, [isA<StateError>()]);
  });
}
