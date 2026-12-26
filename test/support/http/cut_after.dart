import 'reply.dart';
import 'socket_of.dart';

/// Writes [text], with nothing of HTTP around it, and cuts the connection.
Reply cutAfter(String text) {
  return Reply((request) async {
    final socket = await socketOf(request);
    socket.write(text);
    await socket.flush();
    socket.destroy();
  });
}
