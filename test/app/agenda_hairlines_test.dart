import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../support/pixels/capture_pixels.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/agenda_steps.dart';
import '../support/pump/pump_agenda_day.dart';

const double _pixelRatio = 1.25;

int _physical(double logical) => (logical * _pixelRatio).round();

/// Where [color] is in [pixels].
List<int> _placesOf(Color color, List<Color> pixels) {
  return [
    for (final (place, found) in pixels.indexed)
      if (found == color) place,
  ];
}

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    for (final state in ['agenda', 'agendaSized']) {
      testWidgets('at 125% each line of the days and of the hours is one clean '
          'pixel in $state, in ${tone.code}', (tester) async {
        await walkToAgendaState(
          tester,
          state,
          tone: tone,
          pixelRatio: _pixelRatio,
        );
        final photo = await capturePixels(tester);
        final columns = [
          for (var day = 21; day <= 27; day++)
            tester.getRect(find.byKey(ValueKey('column:2026-12-$day'))),
        ];
        final edges = [for (final column in columns) _physical(column.left)];
        final right = _physical(columns.last.right);
        final hours = columns.first;

        // Above the names of the header, and above the first block.
        final header = tester.getRect(find.byKey(const ValueKey('corner')));
        for (final y in [header.top + 2, hours.top + 8]) {
          final row = [
            for (var x = edges.first; x < right; x++) photo.at(x, _physical(y)),
          ];
          expect(_placesOf(colors.line, row), [
            for (final edge in edges) edge - edges.first,
          ]);
          // The ground of the days, and the one of the open day.
          expect(row.toSet().difference({colors.line}), hasLength(2));
        }

        // Between the line of monday and its blocks.
        final column = photo
            .column(edges.first + 1)
            .sublist(
              _physical(hours.top),
              _physical(agendaSight(tester).bottom),
            );
        final hourHeight = state == 'agenda' ? 44.0 : 62.0;
        expect(_placesOf(colors.line, column), [
          for (
            var hour = 0;
            _physical(hour * hourHeight) < column.length;
            hour++
          )
            _physical(hour * hourHeight),
        ]);
        expect(column.toSet(), {colors.bg, colors.line});
      }, variant: onWindows);
    }
  }
}
