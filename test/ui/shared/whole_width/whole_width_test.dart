import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_themed.dart';

const double _pixelRatio = 1.25;

/// Names whose width is not that of one character for each letter counted.
const List<({String what, String name, double? spacing})> _names = [
  // The accent is a letter of its own, drawn over the one before.
  (what: 'an accent', name: 'sau\u0301de', spacing: null),
  (what: 'an emoji', name: 'casa 🏡', spacing: null),
  (what: 'space between the letters', name: 'NORMAL', spacing: 0.78),
];

final Finder _whole = find.byType(WholeWidth);
final Finder _wholeText = find.descendant(
  of: _whole,
  matching: find.byType(Text),
);
const Key _bare = ValueKey('bare');
const Key _neighbor = ValueKey('neighbor');

void main() {
  for (final (:what, :name, :spacing) in _names) {
    testWidgets('a name with $what takes whole pixels, and so does what comes '
        'after it', (tester) async {
      await _pump(tester, _rowOf(name, spacing));

      expectWholePixels([
        tester.getRect(_whole),
        tester.getRect(find.byKey(_neighbor)),
      ], _pixelRatio);
      expect(
        tester.getRect(find.byKey(_neighbor)).left,
        tester.getRect(_whole).right,
      );
    });

    testWidgets('a name with $what is drawn as if it were alone', (
      tester,
    ) async {
      await _pump(tester, _rowOf(name, spacing));

      final alone = tester.getSize(find.byKey(_bare));
      final whole = tester.getSize(_whole);
      expect(tester.getSize(_wholeText), alone);
      expect(tester.getTopLeft(_wholeText), tester.getTopLeft(_whole));
      expect(whole.height, alone.height);
      // Half a physical pixel at most.
      expect(whole.width, moreOrLessEquals(alone.width, epsilon: 0.4));
    });

    testWidgets('a name with $what has the same width before the layout', (
      tester,
    ) async {
      await _pump(tester, _rowOf(name, spacing));

      final box = tester.renderObject<RenderBox>(_whole);
      expect(box.getMaxIntrinsicWidth(double.infinity), box.size.width);
      expect(box.getDryLayout(const BoxConstraints()), box.size);
      // The least width is that of the longest word, also in whole pixels.
      final least = box.getMinIntrinsicWidth(double.infinity);
      final word = tester
          .renderObject<RenderBox>(_wholeText)
          .getMinIntrinsicWidth(double.infinity);
      expect(least, moreOrLessEquals(word, epsilon: 0.4));
      expectWholePixels([Offset.zero & Size(least, 0)], _pixelRatio);
    });
  }

  testWidgets('a parent as wide as it says does not squeeze the child', (
    tester,
  ) async {
    // Each length is rounded to its own side: up in some, down in others.
    for (var length = 1; length <= 8; length++) {
      final name = 'm' * length;
      await _pump(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, key: _bare, style: _style),
            IntrinsicWidth(
              // It may be cut, and would be with half a pixel less.
              child: WholeWidth(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _style,
                ),
              ),
            ),
          ],
        ),
      );

      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: _whole, matching: find.byType(RichText)),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: name);
      expect(
        paragraph.size.width,
        greaterThanOrEqualTo(tester.getSize(find.byKey(_bare)).width),
        reason: name,
      );
    }
  });

  testWidgets('a long name stops where the room ends', (tester) async {
    await _pump(
      tester,
      SizedBox(
        width: 80,
        child: Row(
          children: [
            Flexible(
              child: WholeWidth(
                child: Text(
                  'um nome comprido demais',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _style,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    expect(tester.getSize(_whole).width, lessThanOrEqualTo(80));
    expectWholePixels([tester.getRect(_whole)], _pixelRatio);
  });

  testWidgets('it follows the window to a screen of another scale', (
    tester,
  ) async {
    const name = Align(
      alignment: Alignment.topLeft,
      child: WholeWidth(child: SizedBox(width: 10.3, height: 24)),
    );
    await pumpThemed(tester, name);
    expect(tester.getSize(_whole), const Size(10, 24));

    // The same room as before: only the scale asks for another width.
    await pumpThemed(
      tester,
      name,
      physicalSize: const Size(2400, 1350),
      pixelRatio: 1.25,
    );

    expect(tester.getSize(_whole).width, moreOrLessEquals(10.4));
  });
}

final TextStyle _style = const TerminalTypography().small;

Future<void> _pump(WidgetTester tester, Widget child) {
  return pumpThemed(
    tester,
    Align(alignment: Alignment.topLeft, child: child),
    pixelRatio: _pixelRatio,
  );
}

/// The [name] in whole pixels, with something after it, over the same name
/// alone.
Widget _rowOf(String name, double? spacing) {
  final text = Text(name, style: _style.copyWith(letterSpacing: spacing));
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          WholeWidth(child: text),
          const SizedBox(key: _neighbor, width: 8, height: 20),
        ],
      ),
      KeyedSubtree(key: _bare, child: text),
    ],
  );
}
