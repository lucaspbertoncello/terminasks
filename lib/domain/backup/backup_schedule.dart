import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// How many copies of each kind stay on the computer.
const int _keptOfEachKind = 14;

/// The age at which the bucket deletes a copy: an older one would go up again
/// every day.
const int _daysInBucket = 30;

/// How long to wait after a copy that was not made, or was not sent, before
/// trying again.
const Duration nextTryPause = Duration(minutes: 15);

/// Whether the copy of [today] is still to be made. The ones made before a
/// restore do not count.
bool isBackupDue(List<BackupCopy> copies, {required Day today}) {
  return !copies.any((copy) => !copy.isBeforeRestore && copy.day == today);
}

/// The ones of [copies] to delete: past the 14 newest of the common ones and
/// the 14 newest of the ones made before a restore.
List<BackupCopy> expiredBackups(List<BackupCopy> copies) {
  final newestFirst = [...copies]..sort();
  return [
    for (final isBeforeRestore in [false, true])
      ...newestFirst
          .where((copy) => copy.isBeforeRestore == isBeforeRestore)
          .skip(_keptOfEachKind),
  ];
}

/// Those of [onDisk] to send, the newest first: not [inBucket], not from before
/// a restore, less than 30 days old on [today].
List<BackupCopy> pendingBackups({
  required List<BackupCopy> onDisk,
  required List<BackupCopy> inBucket,
  required Day today,
}) {
  return [
    for (final copy in onDisk)
      if (!copy.isBeforeRestore &&
          !inBucket.contains(copy) &&
          copy.day.daysUntil(today) < _daysInBucket)
        copy,
  ]..sort();
}
