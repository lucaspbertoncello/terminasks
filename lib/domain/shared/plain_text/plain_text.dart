import 'package:terminasks/domain/shared/plain_text/accent_table.dart';

// The accents that are typed apart from their letter.
final RegExp _looseAccent = RegExp(r'[\u0300-\u036f]');

/// [text] with no accents, in lower case and with no space at the ends: the
/// form in which two texts are compared.
String plainText(String text) {
  final letters = text.split('').map((unit) => accentTable[unit] ?? unit);
  return letters.join().replaceAll(_looseAccent, '').toLowerCase().trim();
}
