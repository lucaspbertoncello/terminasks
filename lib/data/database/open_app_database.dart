import 'dart:io';

import 'package:drift/drift.dart' show ApplyInterceptorConnection;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/late_read_ends.dart';

/// How long a query waits for a file that another program is using.
const Duration _busyTimeout = Duration(seconds: 2);

/// How long it sleeps before trying that file again.
const Duration _busyPause = Duration(milliseconds: 20);

/// Opens the database in [file], creating the folder and the file when they are
/// missing.
///
/// Nothing touches the disk until the first query, which is also the one that
/// fails if the file does not open. The queries run in another isolate, so
/// waiting for the disk does not freeze the screen. A new file gets its first
/// rows at the time that [now] gives.
AppDatabase openAppDatabase(File file, {required DateTime Function() now}) {
  // Without WAL: the data stays in a single file, simple to copy as a backup.
  return AppDatabase(
    NativeDatabase.createBackgroundConnection(
      file,
      setup: waitWhenBusy,
    ).interceptWith(LateReadEnds()),
    now: now,
  );
}

/// Makes every query of [database] wait for a file in use, up to two seconds.
///
/// It runs in the isolate of the database, before the first query. A test gives
/// its own [pause], to choose how long each one really lasts.
void waitWhenBusy(
  Database database, {
  void Function(Duration duration) pause = sleep,
}) {
  final waited = Stopwatch();
  // Not PRAGMA busy_timeout: it adds up the pauses it asks for, not the clock.
  database.busyHandler = (count) {
    if (count == 0) {
      waited
        ..reset()
        ..start();
    }
    if (waited.elapsed >= _busyTimeout) {
      return false;
    }
    pause(_busyPause);
    return true;
  };
}
