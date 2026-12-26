import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/version/read_latest_version.dart';
import 'package:terminasks/domain/version/published_version.dart';

import '../../support/http/hold_after.dart';
import '../../support/http/local_server.dart';
import '../../support/http/real_network.dart';
import '../../support/http/slow_answer.dart';
import '../../support/version/sample_answer.dart';

/// An answer that is taken when it comes with 200 and whole.
final String _good = jsonEncode(sampleAnswer());

/// [_good] in eight pieces.
final List<String> _pieces = [
  for (var at = 0; at < 8; at++)
    _good.substring(_good.length * at ~/ 8, _good.length * (at + 1) ~/ 8),
];

/// Time enough to see a connection that was closed, and much less than what a
/// connection left open lasts.
const Duration _toSeeItClosed = Duration(seconds: 2);

void main() {
  useRealNetwork();

  late LocalServer server;
  setUp(() async => server = await LocalServer.start());

  Future<PublishedVersion?> read(int milliseconds) {
    return readLatestVersion(
      server.address,
      patience: Duration(milliseconds: milliseconds),
    );
  }

  test('closes the connection after a good answer', () async {
    final abandoned = Completer<void>();
    server.reply = holdAfter(
      'HTTP/1.1 200 OK\r\ncontent-length: ${_good.length}\r\n\r\n$_good',
      abandoned: abandoned,
    );

    expect(await read(5000), isNotNull);
    await abandoned.future.timeout(_toSeeItClosed);
  });

  test('gives up on silence, and closes the connection', () async {
    final abandoned = Completer<void>();
    server.reply = holdAfter('', abandoned: abandoned);

    expect(await read(500).timeout(const Duration(seconds: 4)), isNull);
    await abandoned.future.timeout(_toSeeItClosed);
  });

  test('takes an answer in pieces that ends in time', () async {
    server.reply = slowAnswer(
      _pieces,
      pause: const Duration(milliseconds: 200),
    );

    expect(await read(10000), PublishedVersion.fromAnswer(sampleAnswer()));
  });

  test('has one time for everything, and not one for each piece', () async {
    server.reply = slowAnswer(
      _pieces,
      pause: const Duration(milliseconds: 200),
    );

    expect(await read(1000), isNull);
  });

  test('gives up after 5 seconds when nothing else is said', () async {
    server.reply = holdAfter('');
    final watch = Stopwatch()..start();

    final published = await readLatestVersion(server.address);

    expect(published, isNull);
    expect(watch.elapsed, greaterThan(const Duration(milliseconds: 4900)));
    expect(watch.elapsed, lessThan(const Duration(seconds: 8)));
  });

  test('gives up on a safe connection that never gets ready', () async {
    final silent = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(silent.close);
    silent.listen((socket) => addTearDown(socket.destroy));

    final published = await readLatestVersion(
      Uri.parse('https://127.0.0.1:${silent.port}/'),
      patience: const Duration(milliseconds: 500),
    ).timeout(const Duration(seconds: 4));

    expect(published, isNull);
  });
}
