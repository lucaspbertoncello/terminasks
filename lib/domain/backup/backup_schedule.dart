import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// How many copies of each kind stay on the computer.
const int _keptOfEachKind = 14;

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
