import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/title/title_pieces.dart';

import '../../../support/oracle/oracle_file.dart';

void main() {
  final today = readOracleFile('title_breaks.json') as Map<String, Object?>;

  for (final entry in oracleEntries(today['pieces'])) {
    final text = entry['text'] as String;

    test('"$text" is divided as in a browser', () {
      expect(_written(text), entry['pieces']);
    });
  }

  test('the spaces are in no piece', () {
    expect(_written(' casa  da praia '), ['casa', 'da', 'praia']);
    expect(_written('  '), isEmpty);
    expect(_written(''), isEmpty);
  });

  test('a minus sign stays with its number after a space', () {
    expect(_written('baixar para -5'), ['baixar', 'para', '-5']);
  });
}

List<String> _written(String text) {
  final letters = text.characters.toList();
  return [
    for (final (:start, :end) in titlePieces(letters))
      letters.sublist(start, end).join(),
  ];
}
