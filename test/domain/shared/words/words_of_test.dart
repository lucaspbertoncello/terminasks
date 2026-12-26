import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/shared/words/words_of.dart';

void main() {
  test('the words of a line leave out the spaces around them', () {
    expect(wordsOf('  nova   Beber\tágua '), ['nova', 'Beber', 'água']);
  });

  test('a line of spaces has no word', () {
    expect(wordsOf('   '), isEmpty);
  });
}
