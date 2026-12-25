import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/look/agenda_state.dart';
import '../../support/pixels/capture_pixels.dart';
import '../../support/pump/pump_agenda.dart';
import '../../support/pump/pump_themed.dart';

const double _ratio = 1.25;

Finder _part(String key) => find.byKey(ValueKey(key));

/// Shows the whole pane in a window of 1536 x 824 at 125%, with hours of
/// [hourHeight].
Future<void> _pumpScaled(WidgetTester tester, double hourHeight) {
  final base = agendaState('agendaNotebook');
  final AgendaState state = (
    look: base.look,
    scene: base.scene,
    openDay: base.openDay,
    size: AgendaSize.standard.withHourHeight(hourHeight),
    scroll: 0,
    firstHour: base.firstHour,
  );
  final controller = ScrollController();
  addTearDown(controller.dispose);
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(Tone.dark).bg,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: agendaPaneOf(state, controller: controller),
        ),
      ),
    ),
    physicalSize: const Size(1536, 824) * _ratio,
    pixelRatio: _ratio,
  );
}

/// Checks that, going the way of [step], only the pixel [at] is of the color of
/// the lines, and that it is not mixed with the ground at its two sides.
void _expectOnePixel(
  ScreenPixels photo,
  (int, int) at,
  (int, int) step, {
  required String reason,
}) {
  final (x, y) = at;
  final (dx, dy) = step;
  final around = [
    for (var offset = -3; offset <= 3; offset++)
      photo.at(x + dx * offset, y + dy * offset),
  ];
  final [before, ..., after] = around;
  expect(around, [
    ...[before, before, before],
    clayPalette(Tone.dark).line,
    ...[after, after, after],
  ], reason: reason);
}

void main() {
  for (final hourHeight in [44.0, 62.0]) {
    testWidgets('at 125% with hours of $hourHeight px, each line of the grid '
        'is one pixel of one color', (tester) async {
      await _pumpScaled(tester, hourHeight);
      final photo = await capturePixels(tester);
      int physical(double logical) => (logical * _ratio).round();

      // The lines of the hours, over a day without blocks at this height.
      final monday = tester.getRect(_part('column:2026-12-21'));
      final x = physical(monday.left + 40);
      for (var hour = 1; hour < 4; hour++) {
        final y = physical(monday.top + hour * hourHeight);
        _expectOnePixel(photo, (x, y), (0, 1), reason: 'the hour $hour');
      }
      // The lines between the days, on a row without blocks.
      final row = physical(monday.top + 8);
      for (var day = 22; day <= 27; day++) {
        final column = tester.getRect(_part('column:2026-12-$day'));
        final at = (physical(column.left), row);
        _expectOnePixel(photo, at, (1, 0), reason: 'the day $day');
      }
    });
  }
}
