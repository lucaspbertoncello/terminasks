import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/ringed_item.dart';
import '../support/drag/block_in_hand.dart';
import '../support/input/has_focus.dart';
import '../support/look/agenda_exceptions.dart';
import '../support/look/agenda_state.dart';
import '../support/look/agenda_states.dart';
import '../support/look/look_differences.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/agenda_steps.dart';
import '../support/pump/pump_agenda_day.dart';

/// The last of the keys that select.
const String _selected = 'plants@2026-12-24';

void main() {
  for (final tone in Tone.values) {
    for (final MapEntry(key: name, value: target)
        in stillAgendaStates.entries) {
      testWidgets('reached from the board, the agenda is the one of today in '
          '$name, in ${tone.code}', (tester) async {
        await withShadows(() async {
          final state = await walkToAgendaState(tester, name, tone: tone);
          expect(agendaTargetOf(tester), target);
          expect(agendaScroll(tester).pixels, state.scroll);
          final first = tester.widget<Text>(_firstHour).data;
          expect(first, '${'${state.firstHour + 1}'.padLeft(2, '0')}:00');

          final differences = await lookDifferences(
            tester,
            state.look,
            tone: tone,
            covers: (path) => isAgendaPartOfToday(path, name),
          );

          expect(differences, isEmpty);
        });
      }, variant: onWindows);
    }

    testWidgets('the keys leave the ring, and the focus, only on the plants of '
        'thursday, in ${tone.code}', (tester) async {
      final state = await walkToAgendaState(
        tester,
        'agendaSelected',
        tone: tone,
      );
      final sight = agendaSight(tester);

      expect(tester.container().read(selectedTaskProvider), _selected);
      expect(hasFocus(tester, agendaBlock(_selected)), isTrue);
      final ringed = [
        for (final id in _blocksOf(state))
          // The photo ends where the window does.
          if (tester.getRect(agendaBlock(id)).bottom < sight.bottom &&
              await isRinged(tester, agendaBlock(id), tone: tone))
            id,
      ];
      expect(ringed, [_selected]);
    }, variant: onWindows);
  }

  test('only two blocks of the same hours are left out', () {
    final leftOut = {
      for (final name in stillAgendaStates.keys)
        for (final path in agendaState(name).look.parts.keys)
          if (!isAgendaPartOfToday(path, name))
            '$name ${path.split('/').first}',
    };

    expect(leftOut, {
      for (final block in swappedAgendaBlocks.keys)
        '$swappedAgendaState $block',
    });
  });
}

/// The first name of the hours: the one of the hour at the top is not drawn.
final Finder _firstHour = find
    .descendant(
      of: find.byKey(const ValueKey('hours')),
      matching: find.byType(Text),
    )
    .first;

/// The ids of the blocks of [state].
Set<String> _blocksOf(AgendaState state) {
  return {
    for (final path in state.look.parts.keys)
      if (path.startsWith('block:') && !path.contains('/'))
        path.substring('block:'.length),
  };
}
