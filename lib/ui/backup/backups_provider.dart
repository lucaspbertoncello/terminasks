import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/ui/backup/backups_copying.dart';
import 'package:terminasks/ui/backup/backups_key.dart';
import 'package:terminasks/ui/backup/backups_messages.dart';
import 'package:terminasks/ui/backup/backups_restoring.dart';
import 'package:terminasks/ui/backup/backups_sending.dart';
import 'package:terminasks/ui/backup/backups_state.dart';

/// What the app knows about the copies of the data.
final NotifierProvider<BackupsNotifier, BackupsState> backupsProvider =
    NotifierProvider(BackupsNotifier.new);

/// Makes the copy of each day, and tries again while it cannot be made. The
/// copies go to the bucket apart from that, with a wait of their own.
class BackupsNotifier extends Notifier<BackupsState> {
  Timer? _nextTry;
  Future<bool>? _underWay;
  bool _isAskedAgain = false;

  late final BackupsCopying _copying = BackupsCopying(ref);
  late final BackupsMessages _messages = BackupsMessages(ref);
  late final BackupsSending _sending = BackupsSending(
    ref,
    messages: _messages,
    read: _read,
    publish: _publish,
  );
  late final BackupsKey _key = BackupsKey(
    ref,
    sending: _sending,
    read: _read,
    publish: _publish,
  );
  late final BackupsRestoring _restoring = BackupsRestoring(
    ref,
    sending: _sending,
    key: _key,
    read: _read,
    publish: _publish,
  );

  @override
  BackupsState build() {
    ref.onDispose(() => _nextTry?.cancel());
    return BackupsState();
  }

  BackupsState _read() => state;

  void _publish(BackupsState next) => state = next;

  /// Makes the copy of the day, if it is due, and then sends what is missing in
  /// the bucket. What refuses them goes to the state, and never to who asked.
  ///
  /// The copy never waits for S3. Asked while another is made, it gives one
  /// more turn at the end of that one: the day may have turned meanwhile.
  Future<void> run() async {
    final hasNewCopy = await _makeCopy();
    if (ref.mounted) {
      await _sending.send(hasNewCopy: hasNewCopy);
    }
  }

  /// Reads the folder of the copies and sends what is missing in the bucket,
  /// for who opened the panel. It never needs the database. What was wrong with
  /// the last copy to restore was of another visit, and leaves at once: no
  /// `build` nor `initState` may call this, as they may not change a provider.
  Future<void> look() async {
    state = state.copyWith(copyProblem: () => null);
    final report = ref.read(reportErrorProvider);
    List<BackupCopy>? copies;
    try {
      copies = await ref.read(backupFolderProvider).list();
    } on Object catch (error, stackTrace) {
      if (ref.mounted) {
        report(error, stackTrace);
      }
    }
    if (ref.mounted) {
      state = state.copyWith(
        onDisk: copies,
        isFolderUnreadable: copies == null,
      );
      await _sending.send();
    }
  }

  /// Checks in S3 the key of these texts, puts it in the vault and starts to
  /// send, which nobody waits for. Gives whether it was saved: why it was not
  /// is in the state.
  Future<bool> saveKey({
    required String bucket,
    required String id,
    required String secret,
  }) => _key.save(bucket: bucket, id: id, secret: secret);

  /// Gives up changing the key, which takes away what was wrong with it.
  void dropKeyProblem() => _key.dropProblem();

  /// Takes the key out of the vault, and gives whether it left.
  Future<bool> forgetKey() => _key.forget();

  /// Brings [copy], checks it and hands it to the startup, which puts it in the
  /// place of the data and opens the app again. Why it did not is in the state.
  ///
  /// Once [isWanted] says no, before that, nothing changes, and nothing is told.
  /// Asked while another is under way, it does nothing.
  Future<void> restore(BackupCopy copy, {required bool Function() isWanted}) =>
      _restoring.restore(copy, isWanted: isWanted);

  /// Makes only the copy, once the wait for it is over. When it goes well, the
  /// copies go to the bucket, unless S3 already refused this key: also with none
  /// that is new, the folder may not have been read until now.
  Future<void> _tryAgain() async {
    final hasNewCopy = await _makeCopy();
    if (!ref.mounted || state.bucket.refusal != null) {
      return;
    }
    if (hasNewCopy || state.problem == null) {
      await _sending.send(hasNewCopy: hasNewCopy);
    }
  }

  /// Makes the copy of the day, if it is due, and gives whether it was made.
  Future<bool> _makeCopy() {
    if (_underWay case final underWay?) {
      _isAskedAgain = true;
      return underWay;
    }
    return _underWay = _makeWhileAsked();
  }

  Future<bool> _makeWhileAsked() async {
    var isNew = false;
    do {
      _isAskedAgain = false;
      isNew = await _turn() || isNew;
    } while (_isAskedAgain && ref.mounted);
    _underWay = null;
    return isNew;
  }

  Future<bool> _turn() async {
    _nextTry?.cancel();
    final copy = await _copying.make(known: state.onDisk);
    if (copy == null || !ref.mounted) {
      return false;
    }
    state = state.copyWith(onDisk: copy.onDisk, problem: () => copy.problem);
    if (copy.problem case final problem?) {
      _nextTry = Timer(nextTryPause, _tryAgain);
      _messages.tellFailure(copyFailedText(problem));
    }
    return copy.isNew;
  }
}
