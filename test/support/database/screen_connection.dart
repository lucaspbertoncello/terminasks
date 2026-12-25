import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// A connection to a new database in memory, for a screen to watch. The
/// [interceptor], when given, hears every query.
///
/// Its streams close as soon as nobody hears them. Otherwise each one would
/// leave a timer running when the test ends, which is a failure.
DatabaseConnection screenConnection({QueryInterceptor? interceptor}) {
  final memory = NativeDatabase.memory();
  return DatabaseConnection(
    interceptor == null ? memory : memory.interceptWith(interceptor),
    closeStreamsSynchronously: true,
  );
}
