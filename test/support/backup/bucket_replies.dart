import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// What the bucket of a test does with a request.
final class Reply {
  /// Creates a reply that does [act], after the whole body arrived when it
  /// [readsBody].
  const Reply(this.act, {this.readsBody = true});

  /// What it does.
  final Future<void> Function(HttpRequest request) act;

  /// Whether it waits for the whole body before.
  final bool readsBody;
}

/// Answers with [status], these [headers] and this [body].
Reply answer(
  int status, {
  String body = '',
  Map<String, String> headers = const {},
}) {
  return answerBytes(status, utf8.encode(body), headers: headers);
}

/// Answers with [status], these [headers] and these [bytes].
Reply answerBytes(
  int status,
  List<int> bytes, {
  Map<String, String> headers = const {},
}) {
  return Reply((request) async {
    final response = request.response
      ..statusCode = status
      ..contentLength = request.method == 'HEAD' ? 0 : bytes.length;
    headers.forEach(response.headers.set);
    if (request.method != 'HEAD') {
      response.add(bytes);
    }
    await response.close();
  });
}

/// Says where the bucket is.
Reply regionIs(String region, {int status = 200}) {
  return answer(status, headers: {'x-amz-bucket-region': region});
}

/// The error that S3 calls [code].
Reply s3Error(int status, String code) {
  return answer(status, body: s3ErrorText(code));
}

/// The body of the error that S3 calls [code].
String s3ErrorText(String code) {
  return '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<Error><Code>$code</Code><Message>Refused.</Message>'
      '<RequestId>4442587FB7D0A2F9</RequestId></Error>';
}

/// A page of the list, with these [keys]. With a [nextToken], there is another.
Reply listOf(List<String> keys, {String? nextToken}) {
  return answer(200, body: listText(keys, nextToken: nextToken));
}

/// The body of a page of the list, with these [keys].
String listText(List<String> keys, {String? nextToken}) {
  return '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<ListBucketResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/">'
      '<Name>examplebucket</Name><Prefix>terminasks/</Prefix>'
      '${nextToken == null ? '' : '<NextContinuationToken>$nextToken'
                '</NextContinuationToken>'}'
      '<KeyCount>${keys.length}</KeyCount><MaxKeys>1000</MaxKeys>'
      '<IsTruncated>${nextToken != null}</IsTruncated>'
      '${[for (final key in keys) '<Contents><Key>$key</Key><Size>434234</Size>'
            '<StorageClass>STANDARD</StorageClass></Contents>'].join()}'
      '</ListBucketResult>';
}

/// The page that a hotel puts in the place of what was asked for.
Reply hotelPage(int status) {
  return answer(
    status,
    body: '<!DOCTYPE html><html><body>Welcome to the hotel</body></html>',
    headers: {'content-type': 'text/html', 'location': '/hotel'},
  );
}

/// Writes [text], with nothing of HTTP around it, and cuts the connection.
Reply cutAfter(String text) {
  return Reply((request) async {
    final socket = await _socketOf(request);
    socket.write(text);
    await socket.flush();
    socket.destroy();
  });
}

/// The start of an answer that does not get to its end, by what it says of its
/// size.
const Map<String, String> halfAnswers = {
  'with its size': 'HTTP/1.1 200 OK\r\ncontent-length: 1000\r\n\r\nhalf',
  'with no size': 'HTTP/1.1 200 OK\r\n\r\nhalf',
};

/// Writes [text], with nothing of HTTP around it, which completes [written],
/// and says nothing else. The connection stays open until who asked gives up,
/// which completes [abandoned].
Reply holdAfter(
  String text, {
  Completer<void>? written,
  Completer<void>? abandoned,
}) {
  return Reply((request) async {
    final socket = await _socketOf(request);
    socket.write(text);
    try {
      await socket.flush();
      written?.complete();
      await socket.drain<void>();
    } finally {
      abandoned?.complete();
    }
  });
}

/// Answers with [pieces], one each [pause].
Reply slowAnswer(List<String> pieces, {required Duration pause}) {
  return Reply((request) async {
    final response = request.response..bufferOutput = false;
    for (final piece in pieces) {
      response.write(piece);
      await response.flush();
      await Future<void>.delayed(pause);
    }
    await response.close();
  });
}

/// Cuts the connection with the body of the request still on its way.
final Reply cutInBody = Reply((request) async {
  final socket = await _socketOf(request);
  await socket.first;
  // To stop reading is not a cut: Linux goes on taking what comes.
  socket.destroy();
}, readsBody: false);

/// Stops reading with the body of the request still on its way.
final Reply stopReading = Reply((request) async {
  final socket = await _socketOf(request);
  socket.listen((_) {}).pause();
}, readsBody: false);

Future<Socket> _socketOf(HttpRequest request) async {
  final socket = await request.response.detachSocket(writeHeaders: false);
  addTearDown(socket.destroy);
  return socket;
}
