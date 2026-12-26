import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_heatmap_detail.dart';
import '../../../support/tasks/sample_task.dart';

const String _long =
    'Montar a lista de músicas da ceia, com uma parte calma para o jantar e '
    'outra para dançar depois';

Heatmap _dayWith(String title, TaskStatus status) {
  final day = Day(2026, 12, 24);
  return Heatmap.of(
    [sampleTask().copyWith(title: title, status: status)],
    categories: const [],
    choice: const HeatChoice(unit: HeatUnit.day),
    openDay: day,
    today: day,
  );
}

// The rows of pixels of [part] that have [ink] from one side to the other,
// which only a line across its text does.
List<int> _linesAcross(ScreenPixels photo, Rect part, Color ink) {
  return [
    for (var y = part.top.round(); y < part.bottom.round(); y++)
      if ([for (var x = part.left.round(); x < part.right.round(); x++) x]
          .every((x) => isCloseColor(photo.at(x, y), ink, 1)))
        y,
  ];
}

// The first letters of the title, after the box and the 10 px beside it.
Rect _titleStart(Rect row, Rect box) {
  return Rect.fromLTRB(box.right + 10, row.top, box.right + 100, row.bottom);
}

void main() {
  for (final tone in Tone.values) {
    testWidgets('the line across a done task goes over its box, on the same '
        'row of pixels, in the ${tone.name} tone', (tester) async {
      await pumpHeatmapDetail(
        tester,
        _dayWith('Regar as plantas', TaskStatus.done),
        tone: tone,
      );
      final row = tester.getRect(detailPart('task:0'));
      final box = tester.getRect(detailPart('task:0', 'box'));
      final colors = clayPalette(tone);

      final photo = await capturePixels(tester);

      final overBox = _linesAcross(photo, box, colors.fg3);
      expect(overBox, hasLength(1));
      expect(_linesAcross(photo, _titleStart(row, box), colors.fg3), overBox);
      // Nothing crosses what is between the two.
      expect(
        isCloseColor(
          photo.at(box.right.round() + 5, overBox.single),
          colors.bg,
          1,
        ),
        isTrue,
      );
    });
  }

  testWidgets('a task to do has no line across it', (tester) async {
    await pumpHeatmapDetail(
      tester,
      _dayWith('Regar as plantas', TaskStatus.todo),
    );
    final box = tester.getRect(detailPart('task:0', 'box'));

    final photo = await capturePixels(tester);

    expect(_linesAcross(photo, box, clayPalette(Tone.dark).fg3), isEmpty);
  });

  testWidgets('a long title goes on in lines of 20 px, and the line across '
      'the box is only on the first one', (tester) async {
    await pumpHeatmapDetail(tester, _dayWith(_long, TaskStatus.done));
    final row = tester.getRect(detailPart('task:0'));
    final box = tester.getRect(detailPart('task:0', 'box'));

    final photo = await capturePixels(tester);

    final fg3 = clayPalette(Tone.dark).fg3;
    final overBox = _linesAcross(photo, box, fg3);
    expect(row.height, 40);
    expect(box.height, 40);
    expect(overBox.single, lessThan(row.top + 20));
    expect(_linesAcross(photo, _titleStart(row, box), fg3), hasLength(2));
  });
}
