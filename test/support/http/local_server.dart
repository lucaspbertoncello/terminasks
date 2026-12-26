import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'answer.dart';
import 'reply.dart';

/// A server on this computer that writes down what arrives and answers it with
/// [reply].
///
/// It answers in 127.0.0.1, and ends with the test.
final class LocalServer {
  LocalServer._(this._server) {
    _server.listen((request) => unawaited(_serve(request)));
  }

  /// Opens a server in a door that nobody is using.
  static Future<LocalServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    return LocalServer._(server);
  }

  final HttpServer _server;

  /// What it does with every request.
  Reply reply = answer(404);

  /// What arrived, in order.
  final List<HttpRequest> received = [];

  /// Where it answers.
  Uri get address => Uri.parse('http://127.0.0.1:${_server.port}');

  /// Stops answering: from here on, nobody is at the address.
  Future<void> stop() => _server.close(force: true);

  Future<void> _serve(HttpRequest request) async {
    received.add(request);
    try {
      if (reply.readsBody) {
        await request.drain<void>();
      }
      await reply.act(request);
    } on IOException {
      // Who asked is gone, which is what many of the tests want.
    }
  }
}
