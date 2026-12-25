import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// How long the system may take to let go of a database that was closed.
const Duration _patience = Duration(seconds: 2);
const Duration _pause = Duration(milliseconds: 20);

/// A folder for the data of the app, of this test alone. It is deleted when the
/// test ends, after what was open in it is closed.
Directory newDataFolder() {
  final folder = Directory.systemTemp.createTempSync('terminasks-backup-');
  addTearDown(() => _deleteWhenFree(folder));
  return folder;
}

/// Windows may hold the file of a database in another isolate for an instant
/// after it was closed.
Future<void> _deleteWhenFree(Directory folder) async {
  final waited = Stopwatch()..start();
  while (true) {
    try {
      return folder.deleteSync(recursive: true);
    } on FileSystemException {
      if (waited.elapsed >= _patience) {
        rethrow;
      }
    }
    await Future<void>.delayed(_pause);
  }
}
