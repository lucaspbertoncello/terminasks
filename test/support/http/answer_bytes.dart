import 'reply.dart';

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
