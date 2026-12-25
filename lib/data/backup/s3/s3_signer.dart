import 'dart:collection';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

const String _algorithm = 'AWS4-HMAC-SHA256';
const String _service = 's3';
const String _endOfScope = 'aws4_request';

/// How many characters of a moment are its day.
const int _dayLength = 8;

/// What a moment in ISO 8601 has and the one of AWS does not.
final RegExp _notInMoment = RegExp(r'[-:]|\.\d+');

/// The headers of a request to S3 with the signature of AWS, version 4:
/// [headers] plus `x-amz-date`, `x-amz-content-sha256` and `authorization`.
///
/// The [uri] is exactly the one that will be sent, with each parameter as
/// `name=value`. All of the [headers], with their names in small letters, enter
/// the signature, and so does the host. The [bodySha256] is in hexadecimal.
Map<String, String> signedHeaders({
  required String method,
  required Uri uri,
  required Map<String, String> headers,
  required String bodySha256,
  required BucketKey key,
  required String region,
  required DateTime now,
}) {
  final moment = now.toUtc().toIso8601String().replaceAll(_notInMoment, '');
  final sent = {
    ...headers,
    'x-amz-date': moment,
    'x-amz-content-sha256': bodySha256,
  };
  final signed = SplayTreeMap.of({...sent, 'host': uri.authority});
  final request = _requestText(method, uri, signed, bodySha256);
  final scope = [
    moment.substring(0, _dayLength),
    region,
    _service,
    _endOfScope,
  ];
  final signature = _signature(
    [
      _algorithm,
      moment,
      scope.join('/'),
      sha256.convert(utf8.encode(request)),
    ].join('\n'),
    secret: key.secret,
    scope: scope,
  );
  return {
    ...sent,
    'authorization':
        '$_algorithm Credential=${key.id}/${scope.join('/')},'
        'SignedHeaders=${_namesOf(signed)},Signature=$signature',
  };
}

/// The request as AWS writes it to check the signature. The [headers] come in
/// the order of their names.
String _requestText(
  String method,
  Uri uri,
  SplayTreeMap<String, String> headers,
  String bodySha256,
) {
  return [
    method,
    // What the HttpClient sends when there is no path.
    uri.path.isEmpty ? '/' : uri.path,
    _sortedQuery(uri),
    for (final MapEntry(key: name, :value) in headers.entries) '$name:$value',
    '',
    _namesOf(headers),
    bodySha256,
  ].join('\n');
}

String _namesOf(SplayTreeMap<String, String> headers) => headers.keys.join(';');

/// The parameters of [uri], as they are written there, in the order of their
/// names.
String _sortedQuery(Uri uri) {
  String nameOf(String parameter) => parameter.split('=').first;
  final parameters = uri.query.split('&')
    ..sort((a, b) => nameOf(a).compareTo(nameOf(b)));
  return parameters.join('&');
}

/// Signs [text] with a key that is worth only for [scope]: each part of it
/// signs the next one, from the [secret] on.
String _signature(
  String text, {
  required String secret,
  required List<String> scope,
}) {
  final signingKey = scope.fold<List<int>>(
    utf8.encode('AWS4$secret'),
    (key, part) => _hmac(key, part).bytes,
  );
  return '${_hmac(signingKey, text)}';
}

Digest _hmac(List<int> key, String text) {
  return Hmac(sha256, key).convert(utf8.encode(text));
}
