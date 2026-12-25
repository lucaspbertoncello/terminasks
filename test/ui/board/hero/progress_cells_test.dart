import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/day_progress.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/hero/progress_cells.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_themed.dart';
import '../../../support/tasks/sample_task.dart';

const Color _ground = Color(0xFF000000);
final _colors = clayPalette(Tone.dark);
final _doing = TerminalTints(_colors, Tone.dark).doingCells;

// Of 4 tasks, one done and one under way: 5 cells done, and up to 7 reached.
const List<TaskStatus> _day = [
  TaskStatus.done,
  TaskStatus.doing,
  TaskStatus.todo,
  TaskStatus.todo,
];

void main() {
  testWidgets('18 cells of 6 px, 2 apart: done, under way and the rest', (
    tester,
  ) async {
    await _pump(tester, _day);
    final pixels = await capturePixels(tester);
    int at(int x) => pixels.column(x)[5].toARGB32();

    expect(tester.getSize(find.byType(ProgressCells)), const Size(144, 10));
    for (var cell = 0; cell < 18; cell++) {
      final color = switch (cell) {
        < 5 => _colors.green,
        < 7 => _doing,
        _ => _colors.line2,
      };
      for (final x in [cell * 8, cell * 8 + 5]) {
        expect(at(x), color.toARGB32(), reason: 'cell $cell at $x');
      }
      for (final x in [cell * 8 + 6, cell * 8 + 7]) {
        expect(at(x), _ground.toARGB32(), reason: 'gap of cell $cell at $x');
      }
    }
  });

  testWidgets('a day with nothing done is all the rest, and another one '
      'draws it again', (tester) async {
    await _pump(tester, const []);
    expect((await capturePixels(tester)).column(0)[5], _colors.line2);

    await _pump(tester, _day);

    expect((await capturePixels(tester)).column(0)[5], _colors.green);
  });

  testWidgets('it is read by what it tells', (tester) async {
    await _pump(tester, _day);

    expect(
      tester.getSemantics(find.byType(ProgressCells)),
      isSemantics(label: '1 feitas e 1 em progresso, de 4'),
    );
  });

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('every cell fills whole pixels at $pixelRatio', (tester) async {
      await _pump(tester, _day, pixelRatio: pixelRatio);

      expectWholePixels([
        tester.getRect(find.byType(ProgressCells)),
      ], pixelRatio);
      final pixels = await capturePixels(tester);
      // The bar alone: beyond it, the screen is empty.
      final bar = tester.getSize(find.byType(ProgressCells)) * pixelRatio;
      final row = {
        for (var x = 0; x < bar.width.round(); x++)
          pixels.column(x)[3].toARGB32(),
      };
      // A side inside a pixel would leave a mixed color.
      expect(row, {
        for (final color in [_colors.green, _doing, _colors.line2, _ground])
          color.toARGB32(),
      });
    });
  }
}

Future<void> _pump(
  WidgetTester tester,
  List<TaskStatus> statuses, {
  double pixelRatio = 1,
}) {
  final tasks = [
    for (final (index, status) in statuses.indexed)
      sampleTask(id: '$index').copyWith(status: status),
  ];
  return pumpThemed(
    tester,
    Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: capturedKey,
        child: ColoredBox(
          color: _ground,
          child: ProgressCells(progress: DayProgress(tasks)),
        ),
      ),
    ),
    pixelRatio: pixelRatio,
  );
}
