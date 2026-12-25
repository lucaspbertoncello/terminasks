import 'dart:convert';
import 'dart:io';

import 'package:terminasks/data/backup/backup_bucket.dart';
import 'package:terminasks/data/backup/guard_backup.dart';
import 'package:terminasks/data/backup/s3/file_sha256.dart';
import 'package:terminasks/data/backup/s3/s3_answer.dart';
import 'package:terminasks/data/backup/s3/s3_connection.dart';
import 'package:terminasks/data/backup/s3/s3_patience.dart';
import 'package:terminasks/data/backup/s3/s3_regions.dart';
import 'package:terminasks/data/backup/s3/s3_request.dart';
import 'package:terminasks/data/backup/s3/uri_encode.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// What S3 answers to who asks for a copy that is not there: the second one
/// when the key may only list the folder.
const Set<String> _maybeGoneCodes = {'NoSuchKey', 'AccessDenied'};

/// The copies in S3, over the network.
final class S3Bucket implements BackupBucket {
  /// The copies that are in [folder], as `terminasks/`.
  S3Bucket({
    required this._folder,
    required DateTime Function() now,
    required this._addressOf,
    this._patience = const S3Patience(),
  }) : _connection = S3Connection(
         now: now,
         connectionLimit: _patience.connection,
       );

  final String _folder;
  final Uri Function({required String bucket, required String region})
  _addressOf;
  final S3Patience _patience;
  final S3Connection _connection;
  late final S3Regions _regions = S3Regions(_connection, addressOf: _addressOf);

  @override
  Future<List<BackupCopy>> list(BucketKey key) async {
    final waited = Stopwatch()..start();
    Duration left() => _patience.list - waited.elapsed;
    final copies = <BackupCopy>[];
    String? nextToken;
    do {
      final answer = await _ask(
        key,
        _listRequest(nextToken, left),
        regionLimit: left,
      );
      if (!answer.isOk) {
        throw answer.failure;
      }
      final page = answer.page;
      copies.addAll(page.keys.map(_copyOf).nonNulls);
      nextToken = page.nextToken;
    } while (nextToken != null);
    return copies..sort();
  }

  @override
  Future<void> send(BucketKey key, BackupCopy copy, File file) {
    return guardBackup(() async {
      final sum = await fileSha256(file);
      final answer = await _ask(
        key,
        S3Request(
          'PUT',
          path: _pathOf(copy),
          headers: {
            HttpHeaders.contentLengthHeader: '${await file.length()}',
            checksumHeader: base64.encode(sum.bytes),
          },
          bodySha256: '$sum',
          body: file.openRead,
          limit: () => _patience.sending,
        ),
      );
      if (!answer.isOk) {
        throw answer.failure;
      }
      // S3 says nothing when it takes a copy: this is somebody else.
      if (answer.text.isNotEmpty) {
        throw const BucketUnreachable();
      }
    });
  }

  @override
  Future<void> fetch(BucketKey key, BackupCopy copy, File target) async {
    final answer = await _ask(
      key,
      S3Request.download(
        path: _pathOf(copy),
        headers: const {'x-amz-checksum-mode': 'ENABLED'},
        save: (body) => _write(body, target),
        limit: () => _patience.silence,
      ),
    );
    if (!answer.isOk) {
      throw _maybeGoneCodes.contains(answer.errorCode)
          ? await _whyNotFetched(key, copy)
          : answer.failure;
    }
    final sum = answer.checksum;
    if (sum != null && sum != base64.encode((await fileSha256(target)).bytes)) {
      throw const CopyNotFetched(RestoreProblem.incomplete);
    }
  }

  @override
  void close() => _connection.close();

  /// Tells a [copy] that is not there from one that [key] may not have.
  Future<BucketFailure> _whyNotFetched(BucketKey key, BackupCopy copy) async {
    try {
      if (!(await list(key)).contains(copy)) {
        return const CopyNotFetched(RestoreProblem.gone);
      }
    } on BucketRefused {
      // The key may do nothing here.
    }
    return const BucketRefused(BackupRefusal(RefusalCause.noPermission));
  }

  /// Sends [request] to the region of the bucket. When S3 says that it is in
  /// another one, everything is done again, once.
  Future<S3Answer> _ask(
    BucketKey key,
    S3Request request, {
    Duration Function()? regionLimit,
  }) async {
    final answer = await _askOnce(key, request, regionLimit: regionLimit);
    if (!answer.isOfAnotherRegion) {
      return answer;
    }
    _regions.forget(key.bucket);
    return _askOnce(key, request, regionLimit: regionLimit);
  }

  Future<S3Answer> _askOnce(
    BucketKey key,
    S3Request request, {
    required Duration Function()? regionLimit,
  }) async {
    final region = await _regions.of(
      key.bucket,
      limit: regionLimit ?? () => _patience.list,
    );
    return _connection.ask(
      request,
      address: _addressOf(bucket: key.bucket, region: region),
      signature: (key: key, region: region),
    );
  }

  S3Request _listRequest(String? token, Duration Function() limit) {
    return S3Request(
      'GET',
      query: [
        if (token != null) 'continuation-token=${uriEncode(token)}',
        'list-type=2',
        'prefix=${uriEncode(_folder)}',
      ].join('&'),
      limit: limit,
    );
  }

  /// The copy that S3 has under [key], or null when it is something else.
  BackupCopy? _copyOf(String key) {
    return key.startsWith(_folder)
        ? BackupCopy.fromFileName(key.substring(_folder.length))
        : null;
  }

  // The folder and the name of a copy have nothing to write in another way.
  String _pathOf(BackupCopy copy) => '/$_folder${copy.fileName}';
}

Future<void> _write(Stream<List<int>> body, File target) async {
  final file = await target.open(mode: FileMode.write);
  try {
    await for (final piece in body) {
      await file.writeFrom(piece);
    }
  } finally {
    await file.close();
  }
}
