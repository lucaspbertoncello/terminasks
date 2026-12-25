import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/links/link_address.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  test('a text is an address as today, but ¤ is a common character', () {
    final entries = oracleEntries(oracleNoteRules('addresses'));
    expect(entries, hasLength(15));
    for (final entry in entries) {
      final text = entry['text'] as String;
      final isToday = entry['isAddress'] as bool;

      expect(
        isLinkAddress(text),
        isToday || text == 'https://a¤b',
        reason: text,
      );
    }
  });

  test('an address has no line break and no mark in it', () {
    expect(isLinkAddress('https://a.example.com\n'), isFalse);
    expect(isLinkAddress('https://a.example.com/\uE000'), isFalse);
    expect(isLinkAddress('https://a.example.com/\uF8FF'), isFalse);
  });

  test('an address alone has the name that it has today', () {
    final entries = oracleEntries(oracleNoteRules('names'));
    expect(entries, hasLength(16));
    for (final entry in entries) {
      final address = entry['address'] as String;

      expect(siteName(address), entry['name'], reason: address);
    }
  });

  test('the usual port of the other scheme is part of the name', () {
    expect(siteName('https://example.com:80'), 'example.com:80');
    expect(siteName('http://example.com:443'), 'example.com:443');
    expect(siteName('HTTPS://example.com:443'), 'example.com');
  });

  for (final address in const [
    'https://[::1',
    'https://a.example.com:porta/x',
    'https://a[b.example.com',
    'mailto:ana@example.com',
  ]) {
    test('$address has no site: its name is itself', () {
      expect(siteName(address), address);
    });
  }

  for (final (address, short) in const [
    ('https://www.example.com/a', 'example.com/a'),
    ('HTTP://WWW.example.com', 'example.com'),
    ('https://frete.example.com/www.', 'frete.example.com/www.'),
    ('mailto:ana@example.com', 'mailto:ana@example.com'),
  ]) {
    test('the menu shows $address as $short', () {
      expect(shortAddress(address), short);
    });
  }
}
