import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/tag/category_ink.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

void main() {
  for (final tone in Tone.values) {
    test('each color of category has the ink of its name, in '
        '${tone.code}', () {
      final colors = clayPalette(tone);

      expect(
        {
          for (final color in CategoryColor.values)
            color.code: categoryInk(color, colors),
        },
        {
          'blue': colors.blue,
          'cyan': colors.cyan,
          'green': colors.green,
          'yellow': colors.yellow,
          'orange': colors.orange,
          'red': colors.red,
          'violet': colors.violet,
          'pink': colors.pink,
        },
      );
    });
  }
}
