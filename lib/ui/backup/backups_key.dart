import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/backup/bucket_key_store_provider.dart';
import 'package:terminasks/data/backup/vault_queue_provider.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/ui/backup/backups_sending.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

/// Changes the key of the bucket, as the person asks: checks it, puts it in the
/// vault and takes it out of there.
final class BackupsKey {
  /// Creates who changes the key of what `sending` sends, in the state that
  /// `read` gives and `publish` takes.
  BackupsKey(
    this._ref, {
    required this._sending,
    required this._read,
    required this._publish,
  });

  final Ref _ref;
  final BackupsSending _sending;
  final BackupsState Function() _read;
  final void Function(BackupsState state) _publish;

  /// The number of the last thing that was asked. A check that is not the last
  /// one was given up.
  int _last = 0;

  /// The end of the last check, which is also over when it is given up.
  Completer<void>? _end;

  /// Waits for the end of the check that is under way, if there is one. It never
  /// throws: how it went is in the state.
  Future<void> waitForCheck() async => _end?.future;

  /// Saves the key of these texts, and gives whether it was saved.
  ///
  /// Why it was not is in the state. While another is on its way, it does
  /// nothing.
  Future<bool> save({
    required String bucket,
    required String id,
    required String secret,
  }) async {
    if (_read().isChecking) {
      return false;
    }
    final key = (bucket: bucket.trim(), id: id.trim(), secret: secret.trim());
    final wrong = BucketKey.problemOf(
      bucket: key.bucket,
      id: key.id,
      secret: key.secret,
    );
    if (wrong != null) {
      _tellProblem((text: wrong.text, field: wrong.field));
      return false;
    }
    return _check(
      BucketKey(bucket: key.bucket, id: key.id, secret: key.secret),
    );
  }

  /// Gives up changing the key: what was wrong with the last one leaves. While
  /// one is on its way, it does nothing.
  void dropProblem() {
    if (!_read().isChecking) {
      _publish(_read().copyWith(keyProblem: () => null));
    }
  }

  /// Takes the key out of the vault, and gives whether it left. A check that is
  /// under way is given up at once.
  Future<bool> forget() async {
    final asked = ++_last;
    _publish(_read().copyWith(isChecking: false, keyProblem: () => null));
    _finish(_end);
    try {
      await _takeOut();
    } on SecretStoreFailure {
      if (_isCurrent(asked)) {
        _tellProblem((text: keyNotForgottenText, field: null));
      }
      return false;
    }
    _tellDone(keyForgottenText);
    return true;
  }

  Future<bool> _check(BucketKey key) async {
    final asked = ++_last;
    final end = _end = Completer<void>();
    _publish(_read().copyWith(isChecking: true, keyProblem: () => null));
    KeyProblem? problem;
    try {
      final hasAnswer = await _isAnswered(key);
      if (_isCurrent(asked)) {
        await _keep(key, asked);
      }
      if (_isCurrent(asked)) {
        _tellDone(hasAnswer ? keySavedText : keySavedUncheckedText);
        return true;
      }
    } on BucketRefused catch (failure) {
      problem = (text: failure.refusal.text, field: failure.refusal.field);
    } on SecretStoreFailure catch (failure) {
      problem = (text: keyNotSavedText(failure.problem), field: null);
    } finally {
      if (_isCurrent(asked)) {
        _publish(
          _read().copyWith(isChecking: false, keyProblem: () => problem),
        );
      }
      _finish(end);
    }
    return false;
  }

  /// Whether S3 answered to [key]. Throws a [BucketRefused] when it said no.
  Future<bool> _isAnswered(BucketKey key) async {
    try {
      await _ref.read(backupBucketProvider).list(key);
      return true;
    } on BucketRefused {
      rethrow;
    } on BucketFailure {
      return false;
    }
  }

  /// Puts [key] in the vault, unless it was given up when its turn comes.
  // The copies follow the vault from inside the queue, so that they do it in
  // the same order, also with a key that nobody waits for any more.
  Future<void> _keep(BucketKey key, int asked) {
    final store = _ref.read(bucketKeyStoreProvider);
    return _ref.read(vaultQueueProvider).run(() async {
      if (_isCurrent(asked)) {
        await store.write(key);
        _sending.startAccount(key);
      }
    });
  }

  Future<void> _takeOut() {
    final store = _ref.read(bucketKeyStoreProvider);
    return _ref.read(vaultQueueProvider).run(() async {
      await store.delete();
      _sending.startAccount(null);
    });
  }

  /// Whether what was asked is still wanted. Asked after every wait.
  bool _isCurrent(int asked) => _ref.mounted && asked == _last;

  void _finish(Completer<void>? end) {
    if (end != null && !end.isCompleted) {
      end.complete();
    }
  }

  void _tellProblem(KeyProblem problem) {
    _publish(_read().copyWith(keyProblem: () => problem));
  }

  void _tellDone(String text) {
    if (_ref.mounted) {
      _ref
          .read(statusMessageProvider.notifier)
          .show(text, kind: StatusMessageKind.success);
    }
  }
}
