import 'dart:async';

import 'reply.dart';
import 'socket_of.dart';

/// Writes [text], with nothing of HTTP around it, which completes [written],
/// and says nothing else. The connection stays open until who asked gives up,
/// which completes [abandoned].
Reply holdAfter(
  String text, {
  Completer<void>? written,
  Completer<void>? abandoned,
}) {
  return Reply((request) async {
    final socket = await socketOf(request);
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
