import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_result.dart';

import '../../support/pump/pump_gate.dart';

void main() {
  testWidgets('closes the database when it leaves the screen', (tester) async {
    final database = WatchedDatabase();
    await pumpGate(tester, first: readyStartup(database: database));
    expect(database.closes, 0);

    await tester.pumpWidget(const SizedBox());

    expect(database.closes, 1);
  });

  testWidgets('closes the database that trying again opened', (tester) async {
    final database = WatchedDatabase();
    await pumpGate(
      tester,
      first: failedStartup,
      load: () async => readyStartup(database: database),
    );
    await tester.tap(find.text('tentar de novo'));
    await tester.pumpAndSettle();
    expect(database.closes, 0);

    await tester.pumpWidget(const SizedBox());

    expect(database.closes, 1);
  });

  testWidgets('closes a database that opened after it left the screen', (
    tester,
  ) async {
    final database = WatchedDatabase();
    final loading = Completer<StartupResult>();
    await pumpGate(tester, first: failedStartup, load: () => loading.future);
    await tester.tap(find.text('tentar de novo'));
    await tester.pumpWidget(const SizedBox());

    loading.complete(readyStartup(database: database));
    await tester.pump();

    expect(database.closes, 1);
  });
}
