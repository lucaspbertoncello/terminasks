import 'dart:async';
import 'dart:io';

import 'package:terminasks/data/backup/backup_bucket.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

/// What S3 answers to one key.
final class BucketAnswers {
  /// The copies that are in the bucket.
  final List<BackupCopy> copies = [];

  /// What asking for the list throws, when there is something.
  Object? listFailsWith;

  /// What sending or fetching each copy throws.
  final Map<BackupCopy, Object> copyFailsWith = {};

  /// What there is in the file of each copy. Fetching one that is not here
  /// writes nothing.
  final Map<BackupCopy, List<int>> contents = {};

  /// What a list waits for, when it is asked with this here.
  Completer<void>? heldList;

  /// What sending or fetching each copy waits for, when it is asked with this
  /// here.
  final Map<BackupCopy, Completer<void>> heldCopies = {};
}

/// The buckets, in memory. Each key has the answers of its own.
///
/// What an answer says is decided when it leaves, and not when it is asked for.
final class FakeBackupBucket implements BackupBucket {
  final Map<BucketKey, BucketAnswers> _answers = {};
  final Completer<void> _closed = Completer();

  /// What was asked, in order, as `list examplebucket` or
  /// `send examplebucket 2026-12-24-081200.sqlite`.
  final List<String> calls = [];

  /// What S3 answers to [key]: an empty bucket, until the test changes it.
  BucketAnswers answersTo(BucketKey key) {
    return _answers.putIfAbsent(key, BucketAnswers.new);
  }

  @override
  Future<List<BackupCopy>> list(BucketKey key) async {
    calls.add('list ${key.bucket}');
    final answers = answersTo(key);
    await _wait(answers.heldList);
    _failWith(answers.listFailsWith);
    return [...answers.copies]..sort();
  }

  /// Keeps [copy], and never opens the [file].
  @override
  Future<void> send(BucketKey key, BackupCopy copy, File file) async {
    calls.add('send ${key.bucket} ${copy.fileName}');
    final answers = answersTo(key);
    await _wait(answers.heldCopies[copy]);
    _failWith(answers.copyFailsWith[copy]);
    answers.copies.add(copy);
  }

  /// Writes in [target] what the answers have for [copy].
  @override
  Future<void> fetch(BucketKey key, BackupCopy copy, File target) async {
    calls.add('fetch ${key.bucket} ${copy.fileName}');
    final answers = answersTo(key);
    await _wait(answers.heldCopies[copy]);
    _failWith(answers.copyFailsWith[copy]);
    if (answers.contents[copy] case final bytes?) {
      await target.writeAsBytes(bytes);
    }
  }

  /// As the real one: what is held ends with no answer, and so does what comes
  /// after. Closing it again does nothing.
  @override
  void close() {
    if (!_closed.isCompleted) {
      _closed.complete();
    }
  }

  Future<void> _wait(Completer<void>? held) async {
    if (held != null) {
      await Future.any([held.future, _closed.future]);
    }
    if (_closed.isCompleted) {
      throw const BucketUnreachable();
    }
  }

  void _failWith(Object? failure) {
    if (failure != null) {
      throw failure;
    }
  }
}
