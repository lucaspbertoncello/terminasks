import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';

/// The error behind [error], inside the wrappers that drift puts around it.
///
/// One comes from crossing to this isolate and the other from a rollback that
/// also failed; the same error may be wrapped many times.
Object databaseCause(Object error) => switch (error) {
  DriftRemoteException(:final remoteCause) => databaseCause(remoteCause),
  CouldNotRollBackException(:final cause) => databaseCause(cause),
  _ => error,
};
