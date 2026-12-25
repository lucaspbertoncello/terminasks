import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/settings/tone.dart';

/// What came out of loading the data of the app.
sealed class StartupResult {
  /// Creates a result.
  const StartupResult();
}

/// The data opened.
final class StartupReady extends StartupResult {
  /// Creates the result with an open [database].
  const StartupReady({
    required this.database,
    required this.tone,
    required this.unknownTone,
  });

  /// The open database. Whoever receives it closes it.
  final AppDatabase database;

  /// The tone in which the app starts.
  final Tone tone;

  /// What was saved as the tone, when the app does not know it.
  final String? unknownTone;
}

/// The data did not open, and nothing was left open.
final class StartupFailed extends StartupResult {
  /// Creates the result of a failure.
  const StartupFailed({required this.location, required this.reason});

  /// The path of the database, or null when not even the path was found.
  final String? location;

  /// Why it failed, in the words of the screen.
  final String reason;
}
