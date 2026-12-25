import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/look/agenda_state.dart';
import '../../support/look/look_differences.dart';
import '../../support/pump/pump_agenda.dart';

const List<String> _states = [
  'agenda',
  'agendaNotebook',
  'agendaSmallest',
  'agendaHours',
  'agendaNextWeek',
  'agendaPastWeek',
  'agendaCrowded',
  'agendaEmpty',
  'agendaSized',
];

/// The blocks and the chips are drawn by others, and the switch of the views is
/// not part of the pane.
bool _isOfThePane(String path) {
  return !path.startsWith('views') &&
      !path.contains('block:') &&
      !path.contains('chip:');
}

/// A block or a chip, and not what is inside it.
bool _isAnItem(String path) {
  final names = path.split('/');
  return (names.length == 1 && names.first.startsWith('block:')) ||
      (names.length == 2 && names.last.startsWith('chip:'));
}

bool _isAt(Rect found, Rect today) {
  const slack = 1.0001;
  return (found.left - today.left).abs() <= slack &&
      (found.top - today.top).abs() <= slack &&
      (found.width - today.width).abs() <= slack &&
      (found.height - today.height).abs() <= slack;
}

void main() {
  for (final name in _states) {
    for (final tone in Tone.values) {
      testWidgets('$name is the agenda of today, in ${tone.code}', (
        tester,
      ) async {
        final state = agendaState(name);
        expect(agendaWeekOf(state).firstHour, state.firstHour);

        final controller = await pumpAgenda(tester, state, tone: tone);
        await tester.pumpAndSettle();

        expect(controller.offset, state.scroll);
        expect(
          await lookDifferences(
            tester,
            state.look,
            tone: tone,
            covers: _isOfThePane,
          ),
          isEmpty,
        );
      });
    }

    testWidgets('the frames of the blocks and of the chips are the ones of '
        'today in $name', (tester) async {
      final state = agendaState(name);
      await pumpAgenda(tester, state);
      final items = state.look.parts.entries.where((e) => _isAnItem(e.key));
      // Of two that start and end together, today puts first the one that the
      // list has first, and the app the one of the first id: the places are the
      // same, and not always whose they are.
      final found = [
        for (final MapEntry(key: path) in items)
          tester.getRect(find.byKey(ValueKey(path.split('/').last))),
      ];

      for (final MapEntry(key: path, value: part) in items) {
        final place = found.indexWhere((rect) => _isAt(rect, part.rect));
        expect(place, isNot(-1), reason: '$path at ${part.rect}: $found');
        found.removeAt(place);
      }
    });
  }
}
