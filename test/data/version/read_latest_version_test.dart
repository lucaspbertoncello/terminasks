import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/version/read_latest_version.dart';
import 'package:terminasks/domain/version/published_version.dart';

import '../../support/http/answer.dart';
import '../../support/http/answer_bytes.dart';
import '../../support/http/cut_after.dart';
import '../../support/http/hotel_page.dart';
import '../../support/http/local_server.dart';
import '../../support/http/real_network.dart';
import '../../support/version/sample_answer.dart';

/// An answer that is taken when it comes with 200 and whole.
final String _good = jsonEncode(sampleAnswer());

const String _ok = 'HTTP/1.1 200 OK\r\n';

/// What is left of an answer when the connection is cut, or what is not HTTP.
final Map<String, String> _broken = {
  'cut before the headers': '',
  'cut in the headers': '${_ok}content-le',
  'cut in the body': '${_ok}content-length: 100000\r\n\r\n$_good',
  'cut in a body of pieces':
      '${_ok}transfer-encoding: chunked\r\n\r\n'
      '${_good.length.toRadixString(16)}\r\n$_good\r\n',
  'with a size that is not a number':
      '${_ok}content-length: many\r\n\r\n$_good',
  'not HTTP': '220 mail.example.com ready\r\n$_good',
};

/// The good answer, with a byte that UTF-8 never has in its title.
List<int> _notText() {
  final bytes = utf8.encode(_good);
  bytes[_good.indexOf('mapa')] = 0xff;
  return bytes;
}

void main() {
  useRealNetwork();

  late LocalServer server;
  setUp(() async => server = await LocalServer.start());

  Future<PublishedVersion?> read() => readLatestVersion(server.address);

  test('gives the version that the server tells', () async {
    server.reply = answer(200, body: _good);

    expect(await read(), PublishedVersion.fromAnswer(sampleAnswer()));
  });

  test('reads the answer as UTF-8', () async {
    final body = jsonEncode(sampleAnswer(name: 'a versão nova'));
    server.reply = answer(200, body: body);

    expect((await read())?.title, 'a versão nova');
  });

  test('asks once for the address, saying only the name of the app', () async {
    server.reply = answer(200, body: _good);

    await readLatestVersion(server.address.resolve('/repos/x/latest?a=1'));

    final request = server.received.single;
    final headers = <String, String>{};
    request.headers.forEach((name, values) => headers[name] = values.join(','));
    expect(request.method, 'GET');
    expect('${request.uri}', '/repos/x/latest?a=1');
    expect(headers, {
      'user-agent': 'terminasks',
      'host': '127.0.0.1:${server.address.port}',
    });
  });

  for (final status in [201, 203, 206, 403, 404, 429, 500, 503]) {
    test('gives none with the status $status', () async {
      server.reply = answer(status, body: _good);

      expect(await read(), isNull);
    });
  }

  for (final status in [301, 302, 303, 307, 308]) {
    test('does not follow a redirection of status $status', () async {
      final other = await LocalServer.start();
      other.reply = answer(200, body: _good);
      server.reply = answer(
        status,
        body: _good,
        headers: {'location': '${other.address}'},
      );

      expect(await read(), isNull);
      expect(other.received, isEmpty);
    });
  }

  for (final (what, reply) in [
    ('a page of HTML', hotelPage(200)),
    ('nothing', answer(200)),
    ('a JSON with something after its end', answer(200, body: '$_good,')),
    ('what is not UTF-8', answerBytes(200, _notText())),
    ('a list of versions', answer(200, body: '[$_good]')),
  ]) {
    test('gives none for $what', () async {
      server.reply = reply;

      expect(await read(), isNull);
    });
  }

  for (final MapEntry(key: what, value: text) in _broken.entries) {
    test('gives none for an answer $what', () async {
      server.reply = cutAfter(text);

      expect(await read(), isNull);
    });
  }

  test('gives none when nobody is at the address', () async {
    final address = server.address;
    await server.stop();

    expect(await readLatestVersion(address), isNull);
  });

  test('gives none when the connection cannot be made safe', () async {
    server.reply = answer(200, body: _good);

    final address = server.address.replace(scheme: 'https');

    expect(await readLatestVersion(address), isNull);
  });
}
