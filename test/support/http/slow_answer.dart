import 'reply.dart';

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
