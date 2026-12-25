import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/look/agenda_state.dart';
import '../../support/pixels/capture_pixels.dart';
import '../../support/pump/pump_agenda.dart';

Finder _part(String key) => find.byKey(ValueKey(key));

void main() {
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
