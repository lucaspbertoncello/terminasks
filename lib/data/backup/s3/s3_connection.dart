import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:terminasks/data/backup/s3/s3_answer.dart';
import 'package:terminasks/data/backup/s3/s3_request.dart';
import 'package:terminasks/data/backup/s3/s3_signer.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

/// Whose signature a request takes, and for which region.
typedef S3Signature = ({BucketKey key, String region});

/// The way to S3: opens, signs, sends and waits.
///
/// What the network refuses is a [BucketUnreachable].
final class S3Connection {
  /// Creates the way to S3, with [connectionLimit] to connect in each request.
  S3Connection({required this._now, required this._connectionLimit});

  final DateTime Function() _now;
  final Duration _connectionLimit;
  final Set<_Exchange> _underWay = {};
  bool _isClosed = false;

  /// Sends [request] to [address], signed when there is a [signature], and
  /// gives what came back, whatever it was.
  ///
  /// What the disk refuses goes on as it came.
  Future<S3Answer> ask(
    S3Request request, {
    required Uri address,
    S3Signature? signature,
  }) async {
    if (_isClosed) {
      throw const BucketUnreachable();
    }
    final exchange = _Exchange(_connectionLimit);
    _underWay.add(exchange);
    try {
      return await exchange.run(
        request,
        uri: address.replace(path: request.path, query: request.query),
        headersOf: (uri) => _headersOf(request, uri, signature),
      );
    } on IOException catch (error) {
      if (error is FileSystemException) {
        rethrow;
      }
      // Without the error: it may tell what was sent.
      throw const BucketUnreachable();
    } finally {
      _underWay.remove(exchange);
      exchange.stop();
    }
  }

  /// Ends what is under way, and refuses what comes after.
  void close() {
    _isClosed = true;
    // Over a copy: one that has a part of its answer leaves the set at once.
    for (final exchange in _underWay.toList()) {
      exchange.stop();
    }
  }

  Map<String, String> _headersOf(
    S3Request request,
    Uri uri,
    S3Signature? signature,
  ) {
    if (signature == null) {
      return request.headers;
    }
    return signedHeaders(
      method: request.method,
      uri: uri,
      headers: request.headers,
      bodySha256: request.bodySha256 ?? '${sha256.convert(const [])}',
      key: signature.key,
      region: signature.region,
      now: _now(),
    );
  }
}

/// One request and its answer, which can be stopped at any moment.
// With a client of its own: closing it is the only thing that ends a request in
// every moment of it, also with the answer half read.
final class _Exchange {
  _Exchange(Duration connectionLimit)
    : _client = HttpClient()
        ..connectionTimeout = connectionLimit
        ..autoUncompress = false;

  final HttpClient _client;
  final Completer<HttpClientRequest> _stopped = Completer();
  Timer? _timer;

  Future<S3Answer> run(
    S3Request request, {
    required Uri uri,
    required Map<String, String> Function(Uri uri) headersOf,
  }) async {
    _giveUpAfter(request.limit());
    // Closing the client does not end a connection that is not safe yet.
    final sent = await Future.any([
      _client.openUrl(request.method, uri),
      _stopped.future,
    ]);
    sent
      ..followRedirects = false
      ..headers.removeAll(HttpHeaders.acceptEncodingHeader);
    headersOf(uri).forEach(sent.headers.set);
    if (request.body case final body?) {
      await sent.addStream(body());
    }
    final answer = await _read(await sent.close(), request);
    // An answer that does not say its size ends well also when it is stopped.
    if (_stopped.isCompleted) {
      throw const SocketException.closed();
    }
    return answer;
  }

  Future<S3Answer> _read(HttpClientResponse answer, S3Request request) async {
    final save = answer.statusCode == HttpStatus.ok ? request.save : null;
    final body = request.save == null
        ? answer
        : answer.map((piece) {
            _giveUpAfter(request.limit());
            return piece;
          });
    await save?.call(body);
    return S3Answer(
      status: answer.statusCode,
      region: answer.headers.value('x-amz-bucket-region'),
      checksum: answer.headers.value(checksumHeader),
      text: save != null
          ? ''
          : await body
                .transform(const Utf8Decoder(allowMalformed: true))
                .join(),
    );
  }

  /// Stops in [time], and not in the time that was given before.
  void _giveUpAfter(Duration time) {
    _timer?.cancel();
    _timer = Timer(time, stop);
  }

  /// Ends the request, if it has not ended yet.
  void stop() {
    _timer?.cancel();
    if (!_stopped.isCompleted) {
      _stopped.completeError(const SocketException.closed());
    }
    _client.close(force: true);
  }
}
