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

/// How many pixels of the [line] color there are around the pixel ([x], [y]),
/// going the way of [step], and whether all of them are of exactly that color.
int _thickness(ScreenPixels photo, (int, int) at, (int, int) step) {
  final line = clayPalette(Tone.dark).line;
  final (x, y) = at;
  final (dx, dy) = step;
  var found = 0;
  for (var offset = -3; offset <= 3; offset++) {
    final color = photo.at(x + dx * offset, y + dy * offset);
    if (color == line) {
      found++;
    }
  }
  return found;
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
        expect(
          _thickness(photo, (x, y), (0, 1)),
          1,
          reason: 'the line of the hour $hour',
        );
      }
      // The lines between the days, on a row without blocks.
      final row = physical(monday.top + 8);
      for (var day = 22; day <= 27; day++) {
        final column = tester.getRect(_part('column:2026-12-$day'));
        expect(
          _thickness(photo, (physical(column.left), row), (1, 0)),
          1,
          reason: 'the line before the day $day',
        );
      }
    });
  }

  testWidgets('the block of the bar counts the header as part of what '
      'scrolls', (tester) async {
    // 747 px of 1039 are seen, from the row 274 on.
    await pumpAgenda(tester, agendaState('agenda'));

    final photo = await capturePixels(tester);
    final column = tester.getRect(_part('scrollbar')).center.dx.floor();
    final block = photo.at(column, 277);

    expect(photo.at(column, 276), isNot(block));
    expect(photo.at(column, 807), block);
    expect(photo.at(column, 808), isNot(block));
  });

  testWidgets('the header paints its own ground: what scrolls under it is not '
      'seen through it', (tester) async {
    final state = agendaState('agenda');
    final controller = await pumpAgenda(tester, state);
    final header = tester.getRect(_part('header:2026-12-22'));
    final tuesday = agendaWeekOf(state).days[1];
    final block = _part('block:${tuesday.blocks.first.task.id}');

    // The middle of the block goes under the foot of a day that is not open.
    controller.jumpTo(tester.getRect(block).center.dy - header.bottom);
    await tester.pump();

    final photo = await capturePixels(tester);
    final bg = clayPalette(Tone.dark).bg;
    final x = tester.getRect(block).left.ceil() + 3;
    final end = header.bottom.floor();
    expect(photo.at(x, end + 4), isNot(bg), reason: 'the block is there');
    expect(photo.at(x, end - 4), bg);
  });

  testWidgets('in the smallest window the header, the strips and 60 px of '
      'hours are seen, and nothing in the bar covers anything', (tester) async {
    final state = agendaState('agendaSmallest');
    await pumpAgenda(tester, state);

    final pane = tester.getRect(_part('agenda'));
    final hours = tester.getRect(_part('hours'));
    expect(pane.bottom - 1 - hours.top, 60);
    expect(tester.getRect(_part('anyTime')).top, greaterThan(pane.top));
    expect(
      tester.getRect(_part('weekText')).right,
      lessThan(tester.getRect(_part('sizeHint')).left),
    );
    expect(
      tester.getRect(_part('sizeHint')).right,
      lessThan(tester.getRect(_part('restore')).left),
    );
  });
}
