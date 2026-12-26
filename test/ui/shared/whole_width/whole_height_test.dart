import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/shared/whole_width/whole_height.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/pump/pump_themed.dart';

const double _pixelRatio = 1.25;

final Finder _whole = find.byType(WholeHeight);
const Key _neighbor = ValueKey('neighbor');

/// A notice of so many [lines], with something below it.
Widget _notice(int lines) {
  return Align(
    alignment: Alignment.topLeft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WholeHeight(
          child: Text(
            List.filled(lines, 'tarefa').join('\n'),
            style: TerminalTypography(font: AppFont.geist).notice,
          ),
        ),
        const SizedBox(key: _neighbor, width: 20, height: 8),
      ],
    ),
  );
}

void main() {
  // Lines of 18 px: 22.5, 45 and 67.5 physical pixels.
  for (final (lines, pixels) in [(1, 23), (2, 45), (3, 68)]) {
    testWidgets('$lines lines at 1.25 take $pixels whole pixels, and what is '
        'below starts on one', (tester) async {
      await pumpThemed(tester, _notice(lines), pixelRatio: _pixelRatio);

      final height = moreOrLessEquals(pixels / _pixelRatio);
      expect(tester.getSize(_whole).height, height);
      expect(tester.getTopLeft(find.byKey(_neighbor)).dy, height);
      // The text itself is drawn as if it were alone.
      final text = tester.getRect(find.byType(RichText));
      expect(text.topLeft, tester.getTopLeft(_whole));
      expect(text.size, Size(tester.getSize(_whole).width, 18.0 * lines));
    });

    testWidgets('$lines lines at 1.25 have the same height before the layout', (
      tester,
    ) async {
      await pumpThemed(tester, _notice(lines), pixelRatio: _pixelRatio);

      final box = tester.renderObject<RenderBox>(_whole);
      final Size(:width, :height) = box.size;
      expect(box.getDryLayout(const BoxConstraints()), box.size);
      expect(box.getMinIntrinsicHeight(double.infinity), height);
      expect(box.getMaxIntrinsicHeight(double.infinity), height);
      // Its width is left as it is.
      expect(box.getMaxIntrinsicWidth(double.infinity), width);
    });
  }

  testWidgets('in a room that is too short, it takes the whole pixels that '
      'fit', (tester) async {
    await pumpThemed(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          // 12.875 physical pixels.
          height: 10.3,
          child: Align(
            alignment: Alignment.topLeft,
            child: WholeHeight(child: SizedBox(width: 20, height: 30)),
          ),
        ),
      ),
      pixelRatio: _pixelRatio,
    );

    expect(tester.getSize(_whole).height, moreOrLessEquals(12 / _pixelRatio));
  });
}
