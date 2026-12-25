import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/input/add_mouse.dart';
import '../../support/look/agenda_state.dart';
import '../../support/look/look_differences.dart';
import '../../support/pixels/style_of.dart';
import '../../support/pump/pump_agenda.dart';

void main() {
  testWidgets('the names of the hours dim again when the mouse leaves their '
      'column', (tester) async {
    await pumpAgenda(tester, agendaState('agenda'));
    final mouse = await addMouse(tester);
    Color? colorOfNine() => styleOf(tester, '09:00')!.color;

    await mouse.moveTo(tester.getCenter(find.byKey(const ValueKey('hours'))));
    await tester.pumpAndSettle();
    expect(colorOfNine(), clayPalette(Tone.dark).fg2);

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(colorOfNine(), clayPalette(Tone.dark).fg3);
  });

  for (final tone in Tone.values) {
    testWidgets('a day of the header under the mouse is the one of today, in '
        '${tone.code}', (tester) async {
      final state = agendaState('agendaHover');
      await pumpAgenda(tester, state, tone: tone);
      final mouse = await addMouse(tester);

      await mouse.moveTo(
        tester.getCenter(find.byKey(const ValueKey('header:2026-12-25'))),
      );
      await tester.pumpAndSettle();

      expect(
        await lookDifferences(
          tester,
          state.look,
          tone: tone,
          covers: (path) => path.startsWith('header:'),
        ),
        isEmpty,
      );
    });

    testWidgets('with the mouse on the hours all the names are brighter, in '
        '${tone.code}', (tester) async {
      final state = agendaState('agendaHover');
      await pumpAgenda(tester, state, tone: tone);
      final mouse = await addMouse(tester);

      await mouse.moveTo(const Offset(40, 700));
      await tester.pumpAndSettle();

      expect(
        await lookDifferences(
          tester,
          state.look,
          tone: tone,
          covers: (path) => path == 'hours' || path.startsWith('hours/'),
        ),
        isEmpty,
      );
    });

    testWidgets('the button that restores the size, under the mouse, is the '
        'one of today, in ${tone.code}', (tester) async {
      final state = agendaState('agendaSizedHover');
      await pumpAgenda(tester, state, tone: tone);
      final mouse = await addMouse(tester);

      await mouse.moveTo(
        tester.getCenter(find.byKey(const ValueKey('restore'))),
      );
      await tester.pumpAndSettle();

      expect(
        await lookDifferences(
          tester,
          state.look,
          tone: tone,
          covers: (path) => path.startsWith('restore'),
        ),
        isEmpty,
      );
    });
  }
}
