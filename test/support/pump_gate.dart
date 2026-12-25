import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/startup_gate.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'fake_app_window.dart';
import 'pump_bar_part.dart';
import 'pump_themed.dart';

/// What comes out of data that another program holds.
const StartupFailed failedStartup = StartupFailed(
  location: 'here/terminasks.sqlite',
  reason: 'outro programa está usando o arquivo',
);

/// Shows the gate over the result of the [first] load, in the returned window.
///
/// The clock stands at [now], or else at [measuredMoment].
Future<FakeAppWindow> pumpGate(
  WidgetTester tester, {
  required StartupResult first,
  Future<StartupResult> Function()? load,
  DateTime? now,
}) async {
  useScreen(tester);
  final window = FakeAppWindow();
  await tester.pumpWidget(
    StartupGate(
      first: first,
      load: load ?? () => throw StateError('Nobody asked to load again.'),
      now: () => now ?? measuredMoment,
      window: window,
    ),
  );
  return window;
}

/// What comes out of data that opened, by default in a [WatchedDatabase].
StartupReady readyStartup({
  AppDatabase? database,
  Tone tone = Tone.dark,
  String? unknownTone,
}) {
  return StartupReady(
    database: database ?? WatchedDatabase(),
    tone: tone,
    unknownTone: unknownTone,
  );
}

/// A database in memory that counts how many times it was closed.
final class WatchedDatabase extends AppDatabase {
  /// Creates an empty database.
  WatchedDatabase() : super(NativeDatabase.memory());

  /// How many times it was closed.
  int closes = 0;

  @override
  Future<void> close() {
    closes++;
    return super.close();
  }
}
