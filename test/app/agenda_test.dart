import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../support/input/click_on.dart';
import '../support/look/agenda_state.dart';
import '../support/look/look_differences.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_day.dart';

const List<String> _states = [
  'agenda',
  'agendaSmallest',
  'agendaPastWeek',
  'agendaSized',
];

/// Shows the whole app as today's app was in the state [name].
Future<AgendaState> _pumpState(
  WidgetTester tester,
  String name,
  Tone tone,
) async {
  final state = agendaState(name);
  final scene = state.scene;
  final container = await pumpDay(
    tester,
    tasks: scene.tasks,
    parts: scene.parts,
    removed: scene.removed,
    categories: scene.categories,
    tone: tone,
    physicalSize: state.look.window,
    readNow: () => scene.now,
    overrides: [
      initialViewProvider.overrideWithValue(AppView.agenda),
      initialAgendaSizeProvider.overrideWithValue(state.size),
    ],
  );
  if (container.read(initialTodayProvider) != state.openDay) {
    container.read(openDayProvider.notifier).open(state.openDay);
    await waitForDatabase(tester);
  }
  // Not to the end: a lit fuse blinks without one.
  await tester.pump(const Duration(seconds: 1));
  return state;
}

void main() {
  for (final name in _states) {
    for (final tone in Tone.values) {
      testWidgets('over the database, the agenda is the one of today in $name, '
          'in ${tone.code}', (tester) async {
        final state = await _pumpState(tester, name, tone);

        expect(agendaScroll(tester).pixels, state.scroll);
        expect(
          await lookDifferences(
            tester,
            state.look,
            tone: tone,
            // The switch of the views has no place on the screen yet.
            covers: (path) => !path.startsWith('views'),
          ),
          isEmpty,
        );
      });
    }
  }

  testWidgets('the button gives the agenda its standard size back', (
    tester,
  ) async {
    final state = await _pumpState(tester, 'agendaSized', Tone.dark);
    final block = agendaBlock('essay');
    final height = tester.getSize(block).height;
    expect(state.size, isNot(AgendaSize.standard));

    await clickOn(tester, find.byKey(const ValueKey('restore')));
    await tester.pump();

    expect(tester.container().read(agendaSizeProvider), AgendaSize.standard);
    expect(tester.getSize(block).height, isNot(height));
  });
}
