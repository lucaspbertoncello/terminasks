import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';

import 'sample_rows.dart';

/// The database as the app opens it, over a file of its own that goes away with
/// the test.
AppDatabase openInBackground() {
  return openAppDatabase(_newFile(), now: () => savedMoment);
}

/// A connection like the one of the app, for a test to put an interceptor over,
/// with a file of its own that goes away with the test.
QueryExecutor executorInBackground() {
  return NativeDatabase.createInBackground(_newFile(), setup: waitWhenBusy);
}

File _newFile() {
  final folder = Directory.systemTemp.createTempSync('terminasks-background-');
  addTearDown(() => folder.deleteSync(recursive: true));
  return File('${folder.path}/terminasks.sqlite');
}
