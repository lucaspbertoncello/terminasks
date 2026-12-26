import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import 'drawn_part.dart';
import 'pump_and_compare.dart';
import 'today_look.dart';

const String _title = 'card:run/title';
const String _clear = 'clearFilters';

void main() {
  final look = TodayLook.read('board');
  final colors = clayPalette(Tone.dark);

  Future<List<String>> differencesOf(
    WidgetTester tester,
    Widget child, {
    required String path,
  }) {
    return pumpAndCompare(tester, look, child, at: path, covers: {path});
  }

  group('a part without text', () {
    final dragging = TodayLook.read('dragging');
    const books = 'card:books';

    testWidgets('differs when its opacity is missing', (tester) async {
      final differences = await pumpAndCompare(
        tester,
        dragging,
        // In the colors of the photo, which are already faded.
        DrawnPart(dragging, books),
        at: books,
        covers: {books},
      );

      expect(differences, ['$books: opacity is 1.00, not 0.40']);
    });

    testWidgets('is the same with its opacity', (tester) async {
      final differences = await pumpAndCompare(
        tester,
        dragging,
        Opacity(
          opacity: 0.4,
          child: DrawnPart(
            dragging,
            books,
            ground: colors.bg2,
            border: colors.line,
          ),
        ),
        at: books,
        covers: {books},
      );

      expect(differences, isEmpty);
    });

    testWidgets('differs when it is faded and should not be', (tester) async {
      const card = 'card:essay';
      final differences = await differencesOf(
        tester,
        Opacity(opacity: 0.5, child: DrawnPart(look, card)),
        path: card,
      );

      expect(differences, [contains('opacity is 0.50, not 1.00')]);
    });
  });

  group('a part with text', () {
    /// The button that is almost transparent, in its colors before that.
    Widget clearButton() {
      return DrawnPart(
        look,
        _clear,
        border: colors.line,
        ground: const Color(0x00000000),
        inside: [DrawnPart(look, '$_clear/key')],
      );
    }

    testWidgets('differs when its opacity is missing', (tester) async {
      final differences = await differencesOf(
        tester,
        clearButton(),
        path: _clear,
      );

      expect(differences, [contains('opacity is 1.00, not 0.42')]);
    });

    testWidgets('differs by a hundredth of opacity', (tester) async {
      final differences = await differencesOf(
        tester,
        Opacity(opacity: 0.43, child: clearButton()),
        path: _clear,
      );

      expect(differences, ['$_clear: opacity is 0.43, not 0.42']);
    });

    testWidgets('has the product of all the opacities around it', (
      tester,
    ) async {
      final differences = await differencesOf(
        tester,
        Opacity(
          opacity: 0.6,
          child: Opacity(opacity: 0.7, child: clearButton()),
        ),
        path: _clear,
      );

      expect(differences, isEmpty);
    });

    testWidgets('has the opacity between it and its text', (tester) async {
      final differences = await differencesOf(
        tester,
        _keyedTitle(Opacity(opacity: 0.5, child: DrawnPart(look, _title))),
        path: _title,
      );

      expect(differences, [contains('opacity is 0.50, not 1.00')]);
    });

    testWidgets('has the opacity of each piece of its text', (tester) async {
      final style = TerminalTypography(font: AppFont.geist).title
          .copyWith(color: colors.fg3, decoration: TextDecoration.lineThrough);
      final differences = await differencesOf(
        tester,
        _keyedTitle(
          SizedBox(
            width: 369,
            height: 24,
            child: Row(
              children: [
                Text('Correr ', style: style),
                Opacity(opacity: 0.5, child: Text('no parque', style: style)),
              ],
            ),
          ),
        ),
        path: _title,
      );

      expect(differences, ['$_title: opacity is 0.50, not 1.00']);
    });

    testWidgets('has the opacity in the middle of an animation', (
      tester,
    ) async {
      final differences = await differencesOf(
        tester,
        KeyedSubtree(
          key: const ValueKey('card:run'),
          child: FadeTransition(
            opacity: const AlwaysStoppedAnimation(0.5),
            child: DrawnPart(look, _title),
          ),
        ),
        path: _title,
      );

      expect(differences, [contains('opacity is 0.50, not 1.00')]);
    });
  });
}

/// [child] inside the keys of the title of the finished card.
Widget _keyedTitle(Widget child) {
  return KeyedSubtree(
    key: const ValueKey('card:run'),
    child: KeyedSubtree(key: const ValueKey('title'), child: child),
  );
}
