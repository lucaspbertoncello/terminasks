import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/app/startup/load_startup.dart';
import 'package:terminasks/app/startup/startup_result.dart';

import '../fakes/recorded_errors.dart';
import '../oracle/measured_moment.dart';

/// Opens [database] as the app does, at the measured moment, and closes it when
/// the test ends. What it reports goes to [errors], when they are given.
Future<StartupResult> startWith(File database, {RecordedErrors? errors}) async {
  final result = await loadStartup(
    databaseFile: () => database,
    now: () => measuredMoment,
    report: (errors ?? RecordedErrors()).report,
  );
  if (result case StartupReady(:final database)) {
    addTearDown(database.close);
  }
  return result;
}

/// The titles of the tasks that the app has once it opens [database], each one
/// once. The app has to open, and is closed.
Future<Set<String>> titlesAtStartup(File database) async {
  final result = await startWith(database);
  if (result is! StartupReady) {
    fail('The app did not open: ${(result as StartupFailed).reason}');
  }
  final rows = await result.database
      .customSelect('SELECT title FROM tasks')
      .get();
  await result.database.close();
  return {for (final row in rows) row.read<String>('title')};
}
