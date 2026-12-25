import 'dart:convert';

final RegExp _kept = RegExp(r'[A-Za-z0-9\-._~]');

/// Writes [text] as AWS wants it in an address: everything but `A-Z`, `a-z`,
/// `0-9`, `-`, `.`, `_` and `~` becomes the code of its bytes in UTF-8.
// Uri.encodeComponent leaves five other signs as they are.
String uriEncode(String text) => utf8.encode(text).map(_encoded).join();

String _encoded(int byte) {
  final character = String.fromCharCode(byte);
  if (_kept.hasMatch(character)) {
    return character;
  }
  return '%${byte.toRadixString(16).toUpperCase().padLeft(2, '0')}';
}
