import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:terminasks/domain/version/published_version.dart';

/// The most that is read of an answer.
const int _largestAnswer = 1024 * 1024;

/// Asks [address] for the last version published.
///
/// Null when there is none, no network, or anything strange, and when it all
/// takes more than [patience]. It never throws, and tells nobody: no network is
/// the common case, and the person asked nothing.
Future<PublishedVersion?> readLatestVersion(
  Uri address, {
  Duration patience = const Duration(seconds: 5),
}) async {
  // With a client of its own: closing it ends the request, also with the answer
  // half read. It does not end a connection that is not ready yet, so
  // connecting has its own limit, and nothing is asked after the time is over.
  final client = HttpClient()
    ..connectionTimeout = patience
    ..autoUncompress = false
    ..userAgent = 'terminasks';
  try {
    return await _versionAt(client, address).timeout(patience);
  } on IOException {
    return null;
  } on TimeoutException {
    return null;
  } on FormatException {
    return null;
  } finally {
    client.close(force: true);
  }
}

Future<PublishedVersion?> _versionAt(HttpClient client, Uri address) async {
  final request = await client.getUrl(address);
  request
    ..followRedirects = false
    ..headers.removeAll(HttpHeaders.acceptEncodingHeader);
  final answer = await request.close();
  if (answer.statusCode != HttpStatus.ok) {
    return null;
  }
  final text = await _textOf(answer);
  return text == null ? null : PublishedVersion.fromAnswer(jsonDecode(text));
}

/// The text of the [answer], or null as soon as it is too large. What it says
/// of its size may be missing, or a lie.
Future<String?> _textOf(Stream<List<int>> answer) async {
  final bytes = BytesBuilder(copy: false);
  await for (final piece in answer) {
    bytes.add(piece);
    if (bytes.length > _largestAnswer) {
      return null;
    }
  }
  return utf8.decode(bytes.takeBytes());
}
