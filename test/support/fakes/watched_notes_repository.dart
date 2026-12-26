import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/notes/notes_repository.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

/// What was given to `write`.
typedef GivenWrite = ({String id, String? title, String? body});

/// The notes in the database of the app, writing down what is written over them
/// and which texts are read. A write waits, or is refused, when a test says so.
final class WatchedNotesRepository extends NotesRepository {
  /// Creates the repository.
  WatchedNotesRepository(super._database, {required super.now});

  /// Each call of `write`, in order, refused or not.
  final List<GivenWrite> written = [];

  /// The id of each note whose text was read, in order.
  final List<String> read = [];

  /// The ids of the notes whose writes are refused.
  final Set<String> refused = {};

  /// Whether the next write to end is refused, whatever its note.
  bool refusesNext = false;

  /// What a refused write throws.
  Object refusal = const WriteFailure(isDiskFull: false, cause: 'refused');

  Completer<void>? _gate;

  /// Leaves each write that starts from now on in the middle, until what this
  /// gives is completed.
  Completer<void> holdWrites() => _gate = Completer<void>();

  @override
  Future<String?> textOf(String id) {
    read.add(id);
    return super.textOf(id);
  }

  @override
  Future<void> write(String id, {String? title, String? body}) async {
    written.add((id: id, title: title, body: body));
    await _gate?.future;
    final isRefused = refusesNext || refused.contains(id);
    refusesNext = false;
    if (isRefused) {
      return Future.error(refusal);
    }
    await super.write(id, title: title, body: body);
  }
}

/// Puts a [WatchedNotesRepository] in the place of the one of the app.
Override watchedNotesRepository() {
  return notesRepositoryProvider.overrideWith(
    (ref) => WatchedNotesRepository(
      ref.watch(appDatabaseProvider),
      now: ref.watch(readNowProvider),
    ),
  );
}
