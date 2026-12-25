import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';

import 'sample_rows.dart';

/// The database as the app opens it, over a file of its own that goes away with
/// the test.
AppDatabase openInBackground() {
  final folder = Directory.systemTemp.createTempSync('terminasks-background-');
  addTearDown(() => folder.deleteSync(recursive: true));
  return openAppDatabase(
    File('${folder.path}/terminasks.sqlite'),
    now: () => savedMoment,
  );
}
