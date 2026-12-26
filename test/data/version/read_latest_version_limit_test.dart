import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/version/read_latest_version.dart';
import 'package:terminasks/domain/version/published_version.dart';

import '../../support/http/answer_bytes.dart';
import '../../support/http/hold_after.dart';
import '../../support/http/local_server.dart';
import '../../support/http/real_network.dart';
import '../../support/http/reply.dart';
import '../../support/version/sample_answer.dart';

const int _oneMegabyte = 1024 * 1024;

/// An answer that is taken, of exactly [size] bytes. It has a letter of two
/// bytes, so that bytes and letters are not the same count.
List<int> _answerOf(int size) {
  final json = utf8.encode(jsonEncode(sampleAnswer(name: 'a versão')));
  return [...json, ...List.filled(size - json.length, 0x20)];
}

/// Answers with [bytes] and does not say how many they are.
Reply _withoutSize(List<int> bytes) {
  return Reply((request) async {
    final response = request.response..add(bytes);
    await response.close();
  });
}

void main() {
  useRealNetwork();

  late LocalServer server;
  setUp(() async => server = await LocalServer.start());

  Future<PublishedVersion?> read() => readLatestVersion(server.address);

  final replies = <(String, Reply Function(List<int>))>[
    ('that says its size', (bytes) => answerBytes(200, bytes)),
    ('that does not say its size', _withoutSize),
  ];

  for (final (what, replyOf) in replies) {
    test('takes an answer of 1 MB $what', () async {
      server.reply = replyOf(_answerOf(_oneMegabyte));

      expect((await read())?.title, 'a versão');
    });

    test('refuses an answer of 1 MB and a byte $what', () async {
      server.reply = replyOf(_answerOf(_oneMegabyte + 1));

      expect(await read(), isNull);
    });
  }

  test('stops at the limit, without waiting for the end', () async {
    final abandoned = Completer<void>();
    final body = utf8.decode(_answerOf(_oneMegabyte + 1));
    server.reply = holdAfter(
      'HTTP/1.1 200 OK\r\n\r\n$body',
      abandoned: abandoned,
    );

    final published = await readLatestVersion(
      server.address,
      patience: const Duration(minutes: 1),
    ).timeout(const Duration(seconds: 20));

    expect(published, isNull);
    await abandoned.future.timeout(const Duration(seconds: 2));
  });
}
