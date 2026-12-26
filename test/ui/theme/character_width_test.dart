import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/theme/character_width.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

void main() {
  final typography = TerminalTypography(font: AppFont.geist);

  test('a character of the body is 9 px wide', () {
    expect(characterWidth(typography.body), 9);
  });

  test('a character of the small text is 7.8 px wide', () {
    expect(characterWidth(typography.small), 7.8);
  });
}
