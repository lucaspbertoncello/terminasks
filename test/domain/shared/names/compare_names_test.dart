import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/shared/names/compare_names.dart';
import 'package:terminasks/domain/shared/names/name_characters.dart';

import '../../../support/oracle/oracle_file.dart';
import '../../../support/oracle/oracle_notes.dart';

void main() {
  final groups = [
    for (final entry in oracleEntries(oracleNoteRules('characters')))
      (entry['group'] as List<Object?>).cast<String>(),
  ];
  final sorted = (oracleNoteRules('sorted') as List<Object?>).cast<String>();

  test('the known characters are the groups of today, in order', () {
    expect(groups, hasLength(108));
    expect(nameCharacters, [for (final group in groups) group.join()]);
  });

  test('the characters of a group are equal to each other', () {
    for (final group in groups) {
      for (final character in group) {
        expect(compareNames(group.first, character), 0, reason: '$group');
      }
    }
  });

  test('every group comes before the one that follows it', () {
    for (var i = 1; i < groups.length; i++) {
      for (final before in groups[i - 1]) {
        for (final after in groups[i]) {
          _expectBefore(before, after);
        }
      }
    }
  });

  test('the names of today stay in their order', () {
    for (var i = 1; i < sorted.length; i++) {
      final (before, after) = (sorted[i - 1], sorted[i]);
      expect(
        compareNames(before, after),
        lessThanOrEqualTo(0),
        reason: '$before before $after',
      );
    }
  });

  test('the pairs that today reads as the same are equal', () {
    final pairs = oracleEntries(oracleNoteRules('same'));
    expect(pairs, hasLength(9));
    for (final entry in pairs) {
      final [a, b] = (entry['pair'] as List<Object?>).cast<String>();
      expect(compareNames(a, b), 0, reason: '$a and $b');
    }
  });

  test('the order of two names does not depend on which is asked first', () {
    expect(sorted, hasLength(74));
    for (final a in sorted) {
      for (final b in sorted) {
        expect(
          compareNames(a, b).sign,
          -compareNames(b, a).sign,
          reason: '$a and $b',
        );
      }
    }
  });

  for (final (name, before, after) in const [
    ('a number is read by its value', 'nota 2', 'nota 10'),
    (
      'a number longer than any integer', 'a 99999999999999999999', //
      'a 100000000000000000000',
    ),
    ('zero before one', 'nota 0', 'nota 1'),
    ('an unseen mark ends a number', '1\uFE0F2', '12'),
    ('a name before the longer one', 'casa', 'casa 2'),
    ('an unknown letter after the last one', 'z', 'ω'),
    ('unknown letters by their code', 'α', 'ω'),
    ('an unknown sign after the signs', '!', '☂'),
    ('an unknown sign before the numbers', '☂', '1'),
    ('an unknown sign before the letters', '☂', 'a'),
    ('unknown signs by their code', '☂', '☃'),
  ]) {
    test(name, () => _expectBefore(before, after));
  }

  for (final (name, a, b) in const [
    ('zeros at the left do not count', 'nota 02', 'nota 2'),
    ('nothing but zeros is zero', '000', '0'),
    ('accents do not count', 'Ação', 'acao'),
    ('accents written apart do not count', 'Ac\u0327a\u0303o', 'acao'),
    ('a letter that is two', 'straße', 'strasse'),
    ('the form of an emoji does not count', '☂\uFE0F', '☂'),
    ('the text form of a sign does not count', '☂\uFE0E', '☂'),
    ('what joins emojis does not count', '☂\u200D☃', '☂☃'),
    ('the case of an unknown letter does not count', 'Ω', 'ω'),
  ]) {
    test(name, () {
      expect(compareNames(a, b), 0);
      expect(compareNames(b, a), 0);
    });
  }
}

void _expectBefore(String before, String after) {
  final reason = '$before before $after';
  expect(compareNames(before, after), lessThan(0), reason: reason);
  expect(compareNames(after, before), greaterThan(0), reason: reason);
}
