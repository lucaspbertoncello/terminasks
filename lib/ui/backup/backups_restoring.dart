import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/ui/backup/backups_key.dart';
import 'package:terminasks/ui/backup/backups_sending.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/backup/restore_backup_provider.dart';
import 'package:terminasks/ui/backup/restore_reason.dart';
import 'package:terminasks/ui/font/font_provider.dart';
import 'package:terminasks/ui/shell/finish_writes.dart';
import 'package:terminasks/ui/tone/tone_provider.dart';

/// Whether the restore is to go on. Asked after every wait.
typedef _GoesOn = bool Function();

/// Takes a copy up to the startup, which puts it in the place of the data.
/// Until then nothing of them changes.
final class BackupsRestoring {
  /// Creates who restores the copies of the state that `read` gives, and hands
  /// to `publish` how it goes. The key of the bucket is the one of `sending`,
  /// and `key` is who changes it.
  BackupsRestoring(
    this._ref, {
    required this._sending,
    required this._key,
    required this._read,
    required this._publish,
  });

  final Ref _ref;
  final BackupsSending _sending;
  final BackupsKey _key;
  final BackupsState Function() _read;
  final void Function(BackupsState state) _publish;

  /// Brings [copy], checks it and hands it to the startup. Why it did not is in
  /// the state, unless [isWanted] says no: then nothing is told.
  ///
  /// While another is under way, it does nothing.
  Future<void> restore(
    BackupCopy copy, {
    required bool Function() isWanted,
  }) async {
    if (_read().isRestoring) {
      return;
    }
    _publish(_read().copyWith(isRestoring: true, copyProblem: () => null));
    bool goesOn() => _ref.mounted && isWanted();
    final report = _ref.read(reportErrorProvider);
    try {
      await _restore(copy, goesOn, report);
    } on Exception catch (failure, stackTrace) {
      final text = restoreReasonOf(failure);
      if (text == null) {
        rethrow;
      }
      _reportDisk(failure, stackTrace, report);
      if (goesOn()) {
        _publish(_read().copyWith(copyProblem: () => (copy: copy, text: text)));
      }
    } finally {
      if (_ref.mounted) {
        _publish(_read().copyWith(isRestoring: false));
      }
    }
  }

  Future<void> _restore(
    BackupCopy copy,
    _GoesOn goesOn,
    ReportError report,
  ) async {
    final folder = _ref.read(backupFolderProvider);
    if (await _prepare(copy, goesOn, report)) {
      await _finishAsked(goesOn);
      if (goesOn()) {
        // Every provider leaves in the middle of it, this one too.
        return _ref.read(restoreBackupProvider)(
          copy,
          tone: _ref.read(toneProvider),
          font: _ref.read(fontProvider),
        );
      }
    }
    await folder.discard();
  }

  /// Waits for what would be lost with the providers: a key that is being
  /// checked, and what was asked to be saved.
  Future<void> _finishAsked(_GoesOn goesOn) async {
    do {
      await _key.waitForCheck();
      if (goesOn()) {
        await finishWrites(_ref.container);
      }
      // `guardar` answers all this time.
    } while (goesOn() && _read().isChecking);
  }

  /// Leaves [copy] ready to take the place of the data. False when it was given
  /// up meanwhile.
  Future<bool> _prepare(
    BackupCopy copy,
    _GoesOn goesOn,
    ReportError report,
  ) async {
    final folder = _ref.read(backupFolderProvider);
    final isHere = _read().onDisk.contains(copy);
    if (!isHere) {
      await _fetch(copy);
      if (!goesOn()) {
        return false;
      }
    }
    try {
      await folder.prepare(copy);
    } on RestoreFailure catch (failure) {
      final mayComeWhole =
          isHere &&
          failure.problem == RestoreProblem.damaged &&
          goesOn() &&
          _isInBucket(copy);
      if (!mayComeWhole || !await _prepareFetched(copy, goesOn, report)) {
        rethrow;
      }
    }
    return goesOn();
  }

  /// Puts the [copy] of the bucket over the broken one of this computer, and
  /// gives whether it is ready.
  Future<bool> _prepareFetched(
    BackupCopy copy,
    _GoesOn goesOn,
    ReportError report,
  ) async {
    try {
      await _fetch(copy);
      if (!goesOn()) {
        return false;
      }
      await _ref.read(backupFolderProvider).prepare(copy);
      return true;
    } on Exception catch (failure, stackTrace) {
      if (restoreReasonOf(failure) == null) {
        rethrow;
      }
      // What the person is told is what was wrong with the first one.
      _reportDisk(failure, stackTrace, report);
      return false;
    }
  }

  /// Brings [copy] from the bucket to the folder, where it stays.
  Future<void> _fetch(BackupCopy copy) async {
    final key = _sending.key;
    if (key == null) {
      throw const CopyNotFetched(RestoreProblem.gone);
    }
    final bucket = _ref.read(backupBucketProvider);
    _publish(_read().copyWith(fetching: () => copy));
    var isHere = false;
    try {
      await _ref
          .read(backupFolderProvider)
          .put(copy, (target) => bucket.fetch(key, copy, target));
      isHere = true;
    } finally {
      if (_ref.mounted) {
        final onDisk = _read().onDisk;
        _publish(
          _read().copyWith(
            fetching: () => null,
            onDisk: isHere ? ({...onDisk, copy}.toList()..sort()) : onDisk,
          ),
        );
      }
    }
  }

  bool _isInBucket(BackupCopy copy) => switch (_read().bucket) {
    BucketListed(:final copies) => copies.contains(copy),
    _ => false,
  };
}

/// Tells [report] of a [failure] of the disk. What is wrong with a copy, and
/// what S3 says, are not errors of the app.
void _reportDisk(Exception failure, StackTrace stack, ReportError report) {
  if (failure case BackupFailure() || RestoreFailure(cause: Object())) {
    report(failure, stack);
  }
}
