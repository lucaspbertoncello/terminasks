import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_note_page.dart';

// The most letters that a name can have.
final String _long = 'a' * 60;

Rect _rectOf(WidgetTester tester, String key) {
  return tester.getRect(find.byKey(ValueKey(key)));
}

void main() {
  for (final (state, isAsking, least) in [
    ('at rest', false, 120.0),
    ('with the question open', true, 80.0),
  ]) {
    for (final ratio in [1.0, 1.25, 1.5]) {
      testWidgets('$state, a folder of 60 letters leaves the title $least px, '
          'at $ratio', (tester) async {
        await pumpNotePage(
          tester,
          notePageOf(
            book: bookNamed(folder: _long, title: _long),
            isAsking: isAsking,
          ),
          pixelRatio: ratio,
        );

        expect(tester.takeException(), isNull);
        final title = _rectOf(tester, 'title');
        final folder = _rectOf(tester, 'folder');
        final ask = _rectOf(tester, 'ask');
        expect(title.left, 16);
        expect(title.width, moreOrLessEquals(least, epsilon: 1));
        expect(folder.left - title.right, moreOrLessEquals(8, epsilon: 0.5));
        expect(ask.left - folder.right, moreOrLessEquals(8, epsilon: 0.5));
        expect(ask.right, moreOrLessEquals(480 - 1 / ratio - 16, epsilon: 0.5));
        final words = tester.widget<Text>(find.text('pasta: $_long'));
        expect(words.overflow, TextOverflow.ellipsis);
      });
    }
  }

  testWidgets('a short name of folder leaves the rest to the title', (
    tester,
  ) async {
    await pumpNotePage(tester, notePageOf(book: bookNamed(title: _long)));

    final words = tester.renderObject<RenderBox>(find.text('pasta: casa'));
    expect(
      words.size.width,
      moreOrLessEquals(words.getMaxIntrinsicWidth(double.infinity), epsilon: 1),
    );
    expect(_rectOf(tester, 'title').width, greaterThan(230));
  });

  testWidgets('a name of 60 letters is cut in the list, which is 360 px wide', (
    tester,
  ) async {
    await pumpNotePage(tester, notePageOf(book: bookNamed(folder: _long)));

    await tester.tap(noteFolder);
    await tester.pumpAndSettle();

    expect(tester.getSize(noteFolderList).width, 360);
    final name = tester.widget<Text>(find.text('$_long/'));
    expect(name.overflow, TextOverflow.ellipsis);
  });
}
