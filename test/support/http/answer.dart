import 'dart:convert';

import 'answer_bytes.dart';
import 'reply.dart';

/// Answers with [status], these [headers] and this [body].
Reply answer(
  int status, {
  String body = '',
  Map<String, String> headers = const {},
}) {
  return answerBytes(status, utf8.encode(body), headers: headers);
}
