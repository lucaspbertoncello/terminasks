import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// A connection to a new database in memory, or to the one in [file], for a
/// screen to watch. The [interceptor], when given, hears every query.
///
/// Its streams close as soon as nobody hears them. Otherwise each one would
/// leave a timer running when the test ends, which is a failure.
DatabaseConnection screenConnection({
  QueryInterceptor? interceptor,
  File? file,
}) {
  final data = file == null ? NativeDatabase.memory() : NativeDatabase(file);
  return DatabaseConnection(
    interceptor == null ? data : data.interceptWith(interceptor),
    closeStreamsSynchronously: true,
  );
}
