import 'package:flutter/foundation.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

/// Why a key was not saved, or not forgotten, and where the person puts it
/// right. Without a field, it is not in what was typed.
typedef KeyProblem = ({String text, BucketKeyField? field});

/// What the app knows about the copies. It never has the key of the bucket.
final class BackupsState {
  /// Creates the state with the copies that are [onDisk], the newest first, and
  /// the [problem] of the one of today.
  BackupsState({
    List<BackupCopy> onDisk = const [],
    this.problem,
    this.bucket = const BucketLooking(),
    this.isFolderUnreadable = false,
    this.isChecking = false,
    this.keyProblem,
  }) : onDisk = List.unmodifiable(onDisk);

  /// The copies on this computer, the newest first.
  final List<BackupCopy> onDisk;

  /// Why the one of today was not made, or null when nothing stopped it.
  final BackupProblem? problem;

  /// What is known about the bucket.
  final BucketStatus bucket;

  /// Whether the folder of the copies could not be read when the person last
  /// looked at them.
  final bool isFolderUnreadable;

  /// Whether a key that was typed is on its way to be saved.
  final bool isChecking;

  /// Why the vault is not as the person asked, or null when nothing is wrong.
  final KeyProblem? keyProblem;

  /// The same state with what is given in the place of what it was.
  BackupsState copyWith({
    List<BackupCopy>? onDisk,
    BackupProblem? Function()? problem,
    BucketStatus? bucket,
    bool? isFolderUnreadable,
    bool? isChecking,
    KeyProblem? Function()? keyProblem,
  }) {
    return BackupsState(
      onDisk: onDisk ?? this.onDisk,
      problem: problem == null ? this.problem : problem(),
      bucket: bucket ?? this.bucket,
      isFolderUnreadable: isFolderUnreadable ?? this.isFolderUnreadable,
      isChecking: isChecking ?? this.isChecking,
      keyProblem: keyProblem == null ? this.keyProblem : keyProblem(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BackupsState &&
        listEquals(other.onDisk, onDisk) &&
        other.problem == problem &&
        other.bucket == bucket &&
        other.isFolderUnreadable == isFolderUnreadable &&
        other.isChecking == isChecking &&
        other.keyProblem == keyProblem;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(onDisk),
    problem,
    bucket,
    isFolderUnreadable,
    isChecking,
    keyProblem,
  );

  @override
  String toString() {
    return 'BackupsState($onDisk, problem: ${problem?.name}, bucket: $bucket, '
        'isFolderUnreadable: $isFolderUnreadable, isChecking: $isChecking, '
        'keyProblem: ${keyProblem?.text})';
  }
}
