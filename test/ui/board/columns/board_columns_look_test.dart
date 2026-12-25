import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/look_differences.dart';
import '../../../support/look/pump_look.dart';
import '../../../support/look/today_look.dart';
import '../../../support/look/today_scene.dart';
import '../../../support/look/written_pieces.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_columns.dart';

// Between the filters and the status bar.
const double _boardTop = 213;
const double _statusBar = 34;

void main() {
  final (now: _, categories: _, :tasks, :crowd) = todayScene();
  final states = <String, ({List<BoardColumn> columns, bool isFiltered})>{
    for (final state in ['board', 'boardNotebook', 'boardSmallest'])
      state: (columns: testColumns(), isFiltered: false),
    'boardFull': (
      columns: testColumns(tasks: [...tasks, ...crowd]),
      isFiltered: false,
    ),
    'emptyDay': (columns: testColumns(tasks: const []), isFiltered: false),
    'noMatch': (
      columns: testColumns(filter: BoardFilter.empty.withText('zebra')),
      isFiltered: true,
    ),
  };

  for (final tone in Tone.values) {
    for (final MapEntry(key: state, value: (:columns, :isFiltered))
        in states.entries) {
      testWidgets('the board is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state);
        await _pumpBoard(tester, look, columns, tone, isFiltered: isFiltered);

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) =>
              path.startsWith(RegExp('column:|card:')) ||
              path.startsWith('board/'),
        );
        expect(differences, isEmpty);
      });
    }

    testWidgets('the dash of a title and the mark of an empty column are the '
        'ones of today, in ${tone.code}', (tester) async {
      final look = TodayLook.read('emptyDay');
      await _pumpBoard(
        tester,
        look,
        testColumns(tasks: const []),
        tone,
        isFiltered: false,
      );
      final photo = await capturePixels(tester);
      final colors = clayPalette(tone);

      // In the photo of today's app, the first title has its dash here.
      expect(isCloseColor(photo.at(40, 240), colors.line2, 1), isTrue);

      // And the mark goes from column 33 or 34 to 40, in rows 276 to 279.
      final ink = [
        for (var x = 29; x < 48; x++)
          for (var y = 264; y < 292; y++)
            if (!isCloseColor(photo.at(x, y), colors.bg, 24)) (x, y),
      ];
      final columns = ink.map((at) => at.$1);
      expect(columns.reduce((a, b) => a < b ? a : b), inInclusiveRange(33, 34));
      expect(columns.reduce((a, b) => a > b ? a : b), inInclusiveRange(39, 40));
      expect(ink.map((at) => at.$2), everyElement(inInclusiveRange(276, 279)));
      // Its pixels are too pale to tell its color.
      final note = find.byKey(const ValueKey('empty')).first;
      expect(
        writtenPieces(tester, note).map((piece) => (piece.$1, piece.$2)).first,
        ('~', colors.line2),
      );
    });

    testWidgets('the name and the count of a column cut the border behind '
        'them, in ${tone.code}', (tester) async {
      await _pumpBoard(
        tester,
        TodayLook.read('emptyDay'),
        testColumns(tasks: const []),
        tone,
        isFiltered: false,
      );
      final photo = await capturePixels(tester);
      final colors = clayPalette(tone);
      final border = tester
          .getRect(find.byKey(const ValueKey('column:todo')))
          .top
          .toInt();
      List<Color> along(double from, double to) => [
        for (var x = from.toInt(); x < to; x++) photo.at(x, border),
      ];

      final name = tester.getRect(find.byKey(const ValueKey('title')).first);
      final count = tester.getRect(find.byKey(const ValueKey('count')).first);
      // The 8 px at the sides of each one have no letter, but the ink of the
      // one beside them may touch the last.
      for (final Rect(:left, :right) in [name, count]) {
        expect(along(left, left + 7), everyElement(colors.bg));
        expect(along(right - 7, right), everyElement(colors.bg));
      }
      // And the border goes on right after them.
      for (final x in [name.right, count.left - 8]) {
        expect(along(x, x + 8), everyElement(colors.line2));
      }
    });
  }

  testWidgets('the border of a column fades with the tone, in 200 ms', (
    tester,
  ) async {
    final look = TodayLook.read('emptyDay');
    final columns = testColumns(tasks: const []);
    await _pumpBoard(tester, look, columns, Tone.dark, isFiltered: false);
    final column = tester.getRect(find.byKey(const ValueKey('column:todo')));
    Future<Color> border() async =>
        (await capturePixels(tester)).at(column.left.toInt(), 600);
    final (dark, light) = (
      clayPalette(Tone.dark).line2,
      clayPalette(Tone.light).line2,
    );

    await _pumpBoard(tester, look, columns, Tone.light, isFiltered: false);
    expect(await border(), dark);
    await tester.pump(const Duration(milliseconds: 100));
    final halfway = Color.lerp(dark, light, Curves.ease.transform(0.5))!;
    expect(isCloseColor(await border(), halfway, 1), isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    expect(await border(), light);
  });
}

Future<void> _pumpBoard(
  WidgetTester tester,
  TodayLook look,
  List<BoardColumn> columns,
  Tone tone, {
  required bool isFiltered,
}) {
  final Size(:width, :height) = look.window;
  return pumpLook(
    tester,
    look,
    testBoard(columns, isFiltered: isFiltered),
    at: Rect.fromLTRB(0, _boardTop, width, height - _statusBar),
    tone: tone,
    fills: true,
  );
}
