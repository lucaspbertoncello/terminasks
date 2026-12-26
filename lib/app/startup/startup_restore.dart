import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

/// A restore that the person asked for: puts the copy in the place of the data,
/// and knows what there is to tell once the app opens again.
final class StartupRestore {
  /// Creates the restore of a copy that was prepared.
  StartupRestore(this._copy);

  final BackupCopy _copy;

  /// Why the data of before are still in the place, or null when the copy is.
  RestoreProblem? _problem;

  /// Whether what came of the first load after the swap was already shown.
  bool _wasShown = false;

  /// Lets go of the database with [close] and puts the copy in its place. The
  /// data go to [backups] as of [moment].
  ///
  /// Never throws: with an error, the app would stay without a screen. What goes
  /// wrong is told to [report]. The place may then be empty, and only what loads
  /// the data again knows how to end that.
  Future<void> swap(
    BackupFolder backups, {
    required Future<void> Function() close,
    required DateTime moment,
    required ReportError report,
  }) async {
    try {
      await close();
      await backups.swap(moment);
    } on Object catch (error, stackTrace) {
      report(error, stackTrace);
      _problem = switch (error) {
        RestoreFailure(:final problem) => problem,
        BackupFailure(:final problem) => problem.whenRestoring,
        _ => RestoreProblem.folder,
      };
    }
  }

  /// What to show of what was [loaded] after the swap. In the first load, why
  /// it was not made matters more than why the data did not open. In the ones
  /// that the person asks for after it, the reason is the one of each.
  StartupResult shownOf(StartupResult loaded) {
    final isFirst = !_wasShown;
    _wasShown = true;
    if (loaded.hasEndedSwap) {
      _problem = null;
    }
    return switch ((loaded, _problem)) {
      (StartupFailed(:final backups), final problem?) when isFirst =>
        StartupFailed(backups: backups, reason: notSwappedText(problem)),
      _ => loaded,
    };
  }

  /// What the app says of it once it opens. The copy has its year when it is not
  /// the one of [today].
  StatusMessage news({required Day today}) => switch (_problem) {
    null => StatusMessage(
      restoredText(_copy, today: today),
      kind: StatusMessageKind.success,
    ),
    final problem => StatusMessage(
      notSwappedText(problem),
      kind: StatusMessageKind.failure,
    ),
  };
}
