import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/notes/notes_repository.dart';

/// The notes saved in the database of the app.
final Provider<NotesRepository> notesRepositoryProvider = Provider(
  (ref) => NotesRepository(
    ref.watch(appDatabaseProvider),
    now: ref.watch(readNowProvider),
  ),
);
