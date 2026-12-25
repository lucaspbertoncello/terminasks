import 'package:flutter/foundation.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

/// What the app knows about the copies.
final class BackupsState {
  /// Creates the state with the copies that are [onDisk], the newest first, and
  /// the [problem] of the one of today.
  BackupsState({List<BackupCopy> onDisk = const [], this.problem})
    : onDisk = List.unmodifiable(onDisk);

  /// The copies on this computer, the newest first.
  final List<BackupCopy> onDisk;

  /// Why the one of today was not made, or null when nothing stopped it.
  final BackupProblem? problem;

  @override
  bool operator ==(Object other) {
    return other is BackupsState &&
        listEquals(other.onDisk, onDisk) &&
        other.problem == problem;
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(onDisk), problem);

  @override
  String toString() => 'BackupsState($onDisk, problem: ${problem?.name})';
}
