import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/theme/character_width.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

void main() {
  const typography = TerminalTypography();

  test('a character of the body is 9 px wide', () {
    expect(characterWidth(typography.body), closeTo(9, 0.05));
  });

  test('a character of the small text is 7.8 px wide', () {
    expect(characterWidth(typography.small), closeTo(7.8, 0.05));
  });
}
