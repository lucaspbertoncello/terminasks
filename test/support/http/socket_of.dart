import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The connection of [request], with nothing of HTTP on it. It ends with the
/// test.
Future<Socket> socketOf(HttpRequest request) async {
  final socket = await request.response.detachSocket(writeHeaders: false);
  addTearDown(socket.destroy);
  return socket;
}
