import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../http/reply.dart';
import 'bucket_replies.dart';
import 'bucket_request.dart';

/// A bucket on this computer, that does what the test tells it to.
///
/// It answers in 127.0.0.1, and ends with the test.
final class BucketServer {
  BucketServer._(this._server)
    : _address = Uri.parse('http://${_server.address.host}:${_server.port}') {
    _server.listen((request) => unawaited(_serve(request)));
  }

  /// Opens a bucket in a door that nobody is using.
  static Future<BucketServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    return BucketServer._(server);
  }

  final HttpServer _server;
  final Uri _address;

  /// What it does with each `HEAD`, in turn. The last one stays.
  List<Reply> regionReplies = [regionIs('sa-east-1')];

  /// What it does with each of the other requests, in turn. The last one stays.
  List<Reply> replies = [listOf(const [])];

  /// What arrived, in order.
  final List<BucketRequest> received = [];

  /// The region of each address that was asked for, in order.
  final List<String> regions = [];

  /// The methods of what arrived, in order.
  List<String> get methods => [for (final request in received) request.method];

  /// The address of every bucket, in every region.
  Uri addressOf({required String bucket, required String region}) {
    regions.add(region);
    return _address;
  }

  /// Stops answering: from here on, nobody is at the address.
  Future<void> stop() => _server.close(force: true);

  Future<void> _serve(HttpRequest request) async {
    final written = BucketRequest(request);
    received.add(written);
    final turns = request.method == 'HEAD' ? regionReplies : replies;
    final reply = turns.length > 1 ? turns.removeAt(0) : turns.single;
    try {
      if (reply.readsBody) {
        await request.forEach(written.body.addAll);
      }
      await reply.act(request);
    } on IOException {
      // Who asked is gone, which is what many of the tests want.
    }
  }
}
