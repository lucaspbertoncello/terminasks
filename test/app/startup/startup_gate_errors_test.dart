import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';

import '../../support/fakes/recorded_errors.dart';
import '../../support/pump/pump_gate.dart';

void main() {
  late RecordedErrors errors;

  setUp(() => errors = RecordedErrors());

  testWidgets(
    'a read that fails is reported once, with its name and its stack',
    (tester) async {
      await pumpGate(tester, first: await _withoutCategories(), errors: errors);
      await tester.pumpAndSettle();

      final (error, stack) = errors.all.single;
      expect(error, isA<SqliteException>());
      expect(stack.toString(), startsWith('StreamProvider<List<Category>>\n'));
      expect(stack.toString(), contains('package:drift/'));
    },
  );

  testWidgets('a write that fails is reported', (tester) async {
    await pumpGate(tester, first: readyStartup(), errors: errors);
    final failure = Exception('disk full');

    tester
        .container()
        .read(writeQueueProvider)
        .run<void>(() => throw failure)
        .ignore();
    await tester.pump();

    expect(errors.errors, [failure]);
  });

  testWidgets(
    'what the app opened by trying again reports has the same place',
    (tester) async {
      final ready = await _withoutCategories();
      await pumpGate(
        tester,
        first: failedStartup,
        load: () async => ready,
        errors: errors,
      );
      await tester.pumpAndSettle();
      expect(errors.all, isEmpty);

      await tester.tap(find.text('tentar de novo'));
      await tester.pumpAndSettle();

      expect(errors.errors, [isA<SqliteException>()]);
    },
  );
}

/// Data that opened, and in which nobody can read the categories.
Future<StartupReady> _withoutCategories() async {
  final database = WatchedDatabase();
  await database.customStatement('DROP TABLE categories');
  return readyStartup(database: database);
}
