import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/single_spaces/single_spaces.dart';

void main() {
  test('spaces, tabs and line breaks in a row become one space', () {
    expect(withSingleSpaces('a  b\tc\r\n\n d\fe'), 'a b c d e');
  });

  test('the space that keeps two words together stays', () {
    expect(withSingleSpaces('10\u00A0\u00A0km'), '10\u00A0\u00A0km');
  });
}
