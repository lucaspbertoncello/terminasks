import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/backup/backup_repository_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// What the copy of the day came to.
typedef DayCopy = ({
  List<BackupCopy> onDisk,
  BackupProblem? problem,
  bool isNew,
});

/// Puts the copy of the day in the folder of the copies.
final class BackupsCopying {
  /// Creates who makes the copy with what the app has.
  const BackupsCopying(this._ref);

  final Ref _ref;

  /// Makes the copy, if it is due, and gives what is known then, which is what
  /// was [known] when the folder cannot be read. Null when the app let go of
  /// this meanwhile.
  Future<DayCopy?> make({required List<BackupCopy> known}) async {
    final report = _ref.read(reportErrorProvider);
    final List<BackupCopy> copies;
    try {
      copies = await _ref.read(backupFolderProvider).list();
    } on Object catch (error, stackTrace) {
      report(error, stackTrace);
      return (onDisk: known, problem: _problemOf(error), isNew: false);
    }
    if (!_ref.mounted) {
      return null;
    }
    final now = _ref.read(readNowProvider)();
    if (!isBackupDue(copies, today: Day.of(now))) {
      return (onDisk: await _tidy(copies), problem: null, isNew: false);
    }
    final BackupCopy? made;
    try {
      made = await _copyAt(now);
    } on Object catch (error) {
      // The queue of writes already reported it.
      return (onDisk: copies, problem: _problemOf(error), isNew: false);
    }
    if (!_ref.mounted) {
      return null;
    }
    if (made == null) {
      return (onDisk: copies, problem: null, isNew: false);
    }
    final all = [made, ...copies]..sort();
    return (onDisk: await _tidy(all), problem: null, isNew: true);
  }

  /// Null when there is nothing to copy. In the queue, since SQLite does not
  /// copy a database in the middle of a transaction.
  Future<BackupCopy?> _copyAt(DateTime moment) {
    final repository = _ref.read(backupRepositoryProvider);
    final folder = _ref.read(backupFolderProvider);
    return _ref
        .read(writeQueueProvider)
        .run(() => repository.copyInto(folder, moment: moment));
  }

  /// Takes away what is not to stay, and gives the copies that are left.
  ///
  /// The copy of today is already there: a failure in here is only reported,
  /// and leaves the [known] ones.
  Future<List<BackupCopy>> _tidy(List<BackupCopy> known) async {
    final report = _ref.read(reportErrorProvider);
    final folder = _ref.read(backupFolderProvider);
    try {
      await folder.tidy();
      return _ref.mounted ? await folder.list() : known;
    } on Object catch (error, stackTrace) {
      report(error, stackTrace);
      return known;
    }
  }
}

BackupProblem _problemOf(Object error) => switch (error) {
  BackupFailure(:final problem) => problem,
  _ => BackupProblem.other,
};
