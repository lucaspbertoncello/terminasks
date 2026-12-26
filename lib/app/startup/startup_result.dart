import 'package:terminasks/app/startup/saved_look.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

/// What came out of loading the data of the app.
sealed class StartupResult {
  /// Creates a result.
  const StartupResult({this.hasEndedSwap = false});

  /// Whether the data are the ones of a copy whose swap was cut in the middle,
  /// and that this load ended.
  final bool hasEndedSwap;

  /// The copies of the data, or null when not even the place of the data was
  /// found.
  BackupFolder? get backups;
}

/// The data opened.
final class StartupReady extends StartupResult {
  /// Creates the result with an open [database].
  const StartupReady({
    required this.database,
    required this.backups,
    required this.look,
    required this.today,
    required this.movedCount,
    required this.rolloverFailure,
    required this.hasLostData,
    super.hasEndedSwap,
  });

  /// The open database. Whoever receives it closes it.
  final AppDatabase database;

  @override
  final BackupFolder backups;

  /// How the app looked when it was last used, and opens.
  final SavedLook look;

  /// The day it was when the data opened, and to which the tasks left open
  /// before it were taken.
  final Day today;

  /// How many tasks went to the late ones of [today].
  final int movedCount;

  /// Why those tasks are still where they were, or null when none had to stay.
  final WriteFailure? rolloverFailure;

  /// Whether the database began empty in the place of data that were gone, with
  /// copies of them on this computer.
  final bool hasLostData;
}

/// A copy is taking the place of the data, and nothing is open.
final class StartupSwapping extends StartupResult {
  /// Creates what is shown meanwhile, in the [tone] and in the [font] that the
  /// app was in.
  const StartupSwapping({required this.tone, required this.font});

  /// The tone of the window.
  final Tone tone;

  /// The font of the window.
  final AppFont font;

  /// Nobody touches the copies meanwhile.
  @override
  BackupFolder? get backups => null;
}

/// The data did not open, and nothing was left open.
final class StartupFailed extends StartupResult {
  /// Creates the result of a failure.
  const StartupFailed({
    required this.backups,
    required this.reason,
    super.hasEndedSwap,
  });

  @override
  final BackupFolder? backups;

  /// The path of the database, or null when not even the path was found.
  String? get location => backups?.database.path;

  /// Why it failed, in the words of the screen.
  final String reason;
}
