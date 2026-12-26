import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/backup/bucket_key_store_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/domain/backup/notice/backup_notices.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/backup/backups_messages.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

/// Sends to the bucket the copies that are missing there, and tries again while
/// nobody answers.
///
/// It is the only one that keeps the key: the state gets the name of the
/// bucket. Each key starts a new account, and what was under way for the one
/// before changes nothing any more.
final class BackupsSending {
  /// Creates who sends the copies of the state that `read` gives, and hands to
  /// `publish` what it finds out about the bucket.
  BackupsSending(
    this._ref, {
    required this._messages,
    required this._read,
    required this._publish,
  }) {
    _ref.onDispose(() => _nextTry?.cancel());
  }

  /// How long to wait after a copy that was not made, or was not sent.
  static const Duration pause = Duration(minutes: 15);

  final Ref _ref;
  final BackupsMessages _messages;
  final BackupsState Function() _read;
  final void Function(BackupsState state) _publish;

  int _account = 0;
  BucketKey? _key;
  Timer? _nextTry;
  Future<void>? _underWay;
  bool _isAsked = false;

  /// Whether a copy was made, and nobody looked for the key since then.
  bool _hasNewCopy = false;

  BucketStatus get _status => _read().bucket;

  set _status(BucketStatus status) {
    _publish(_read().copyWith(bucket: status));
  }

  /// Sends what is missing. [hasNewCopy] tells that a copy was just made.
  ///
  /// Asked while another is under way with the same key, it gives one more turn
  /// at the end of that one.
  Future<void> send({bool hasNewCopy = false}) {
    _isAsked = true;
    _hasNewCopy = _hasNewCopy || hasNewCopy;
    final account = _account;
    // In a microtask, so that no turn ends before it is under way.
    return _underWay ??= Future.microtask(() => _sendWhileAsked(account));
  }

  /// Goes on with [key], which is now the one in the vault, or with none.
  void startAccount(BucketKey? key) {
    if (!_ref.mounted) {
      return;
    }
    _account++;
    _key = key;
    _nextTry?.cancel();
    _underWay = null;
    _isAsked = false;
    _hasNewCopy = false;
    if (key == null) {
      _status = const BucketWithoutKey();
    } else {
      _status = BucketLooking(bucket: key.bucket);
      unawaited(send());
    }
  }

  /// Whether what was started for [account] still counts. Asked after every
  /// wait: the app may have closed, and the key may be another.
  bool _isCurrent(int account) => _ref.mounted && account == _account;

  Future<void> _sendWhileAsked(int account) async {
    try {
      while (_isCurrent(account) && _isAsked) {
        _isAsked = false;
        await _turn(account);
      }
    } finally {
      if (_isCurrent(account)) {
        _underWay = null;
      }
    }
  }

  Future<void> _turn(int account) async {
    _nextTry?.cancel();
    final key = _key ?? await _findKey(account);
    if (key == null) {
      return;
    }
    _hasNewCopy = false;
    _status = _status.whileAsking(key.bucket);
    try {
      await _sendMissing(account, key);
    } on BucketFailure catch (failure) {
      if (_isCurrent(account)) {
        _stopAt(failure, key.bucket);
      }
    }
  }

  /// The key that is in the vault, or null when there is none or [account] is
  /// over. One that is found stays until the app closes.
  Future<BucketKey?> _findKey(int account) async {
    final key = await _ref.read(bucketKeyStoreProvider).read();
    if (!_isCurrent(account)) {
      return null;
    }
    _key = key;
    if (key == null) {
      _status = const BucketWithoutKey();
      if (_hasNewCopy) {
        _hasNewCopy = false;
        _messages.tellNoKey();
      }
    }
    return key;
  }

  Future<void> _sendMissing(int account, BucketKey key) async {
    var copies = await _ref.read(backupBucketProvider).list(key);
    if (!_isCurrent(account)) {
      return;
    }
    final pending = pendingBackups(
      onDisk: _read().onDisk,
      inBucket: copies,
      today: Day.of(_ref.read(readNowProvider)()),
    );
    void show() => _status = _status.withCopies(
      copies,
      bucket: key.bucket,
      isAllThere: pending.every(copies.contains),
    );
    show();
    for (final copy in pending) {
      final isThere = await _sendOne(account, key, copy);
      if (!_isCurrent(account)) {
        return;
      }
      if (isThere) {
        copies = [copy, ...copies]..sort();
        show();
      }
    }
  }

  /// Whether [copy] went up. One that cannot be read is reported, and does not
  /// stop the others.
  Future<bool> _sendOne(int account, BucketKey key, BackupCopy copy) async {
    final file = _ref.read(backupFolderProvider).fileOf(copy);
    try {
      await _ref.read(backupBucketProvider).send(key, copy, file);
      return true;
    } on BackupFailure catch (failure, stackTrace) {
      if (_isCurrent(account)) {
        _ref.read(reportErrorProvider)(failure, stackTrace);
      }
      return false;
    }
  }

  /// Leaves the rest for later: for when somebody asks, after a refusal, or for
  /// the end of a [pause], when nobody answered.
  void _stopAt(BucketFailure failure, String bucket) {
    switch (failure) {
      case BucketRefused(:final refusal):
        _status = _status.refusedWith(refusal, bucket: bucket);
        _messages.tellFailure(copiesRefusedText(refusal));
      case BucketUnreachable() || CopyNotFetched():
        _status = _status.withoutAnswer(bucket);
        _nextTry = Timer(pause, send);
    }
  }
}
