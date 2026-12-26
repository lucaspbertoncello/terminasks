import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import 'copy_named.dart';

/// The day of `backup_look.json`.
final Day backupsToday = Day(2026, 12, 24);

/// The bucket of the drawn panel.
const String drawnBucket = 'copias-do-terminasks';

final BackupCopy todayCopy = copyNamed('2026-12-24-081200.sqlite');
final BackupCopy beforeRestoreCopy = copyNamed(
  '2026-12-23-094000-antes-de-restaurar.sqlite',
);
final BackupCopy yesterdayCopy = copyNamed('2026-12-23-075800.sqlite');
final BackupCopy tuesdayCopy = copyNamed('2026-12-22-083100.sqlite');

/// The one that only the bucket has.
final BackupCopy mondayCopy = copyNamed('2026-12-21-100500.sqlite');

/// The copies of the computer in the drawn panel.
final List<BackupCopy> drawnOnDisk = [
  todayCopy,
  beforeRestoreCopy,
  yesterdayCopy,
  tuesdayCopy,
];

/// The copies of the bucket in the drawn panel.
final List<BackupCopy> drawnInBucket = [
  todayCopy,
  yesterdayCopy,
  tuesdayCopy,
  mondayCopy,
];

const BackupRefusal _unknownKey = BackupRefusal(RefusalCause.unknownKey);

/// The bucket that said it has [copies].
BucketListed listed(List<BackupCopy> copies, {BackupRefusal? refusal}) {
  return BucketListed(bucket: drawnBucket, copies: copies, refusal: refusal);
}

/// One copy a day at 08:12, from today back, in both places.
BackupsState _manyCopies() {
  final copies = [
    for (var ago = 0; ago < 24; ago++)
      copyNamed('${backupsToday.addDays(-ago)}-081200.sqlite'),
  ];
  return BackupsState(onDisk: copies, bucket: listed(copies));
}

/// The state that the panel shows in the [state] of `backup_look.json`.
///
/// Throws an [ArgumentError] when there is no such state.
BackupsState drawnBackups(String state) {
  final full = BackupsState(onDisk: drawnOnDisk, bucket: listed(drawnInBucket));
  final noKey = BackupsState(
    onDisk: [todayCopy],
    bucket: const BucketWithoutKey(),
  );
  return switch (state) {
    'backups' || 'backupsChange' || 'backupsHover' || 'backupsAsk' => full,
    'backupsNoKey' => noKey,
    'backupsChecking' => noKey.copyWith(isChecking: true),
    'backupsRefused' => noKey.copyWith(
      keyProblem: () => (
        text: const BackupRefusal(RefusalCause.wrongSecret).text,
        field: BucketKeyField.secret,
      ),
    ),
    'backupsFailing' => full.copyWith(
      bucket: listed(drawnInBucket.sublist(1), refusal: _unknownKey),
    ),
    'backupsRevoked' => full.copyWith(
      bucket: const BucketClosed(bucket: drawnBucket, refusal: _unknownKey),
    ),
    'backupsLooking' => full.copyWith(
      bucket: const BucketLooking(bucket: drawnBucket),
    ),
    'backupsFetching' => full.copyWith(
      isRestoring: true,
      fetching: () => mondayCopy,
    ),
    'backupsNotRestored' => full.copyWith(
      copyProblem: () => (copy: mondayCopy, text: RestoreProblem.newer.text),
    ),
    'backupsEmpty' => BackupsState(
      problem: BackupProblem.diskFull,
      bucket: const BucketWithoutKey(),
    ),
    'backupsSmallest' => _manyCopies(),
    _ => throw ArgumentError.value(state, 'state', 'It was not drawn'),
  };
}
