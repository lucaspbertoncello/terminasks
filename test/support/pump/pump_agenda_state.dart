import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/agenda/initial_agenda_size_provider.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../look/agenda_state.dart';
import 'pump_day.dart';

/// Shows the whole app as today's app was in the state [name].
Future<AgendaState> pumpAgendaState(
  WidgetTester tester,
  String name,
  Tone tone,
) async {
  final state = agendaState(name);
  final container = await pumpAgendaScene(
    tester,
    state,
    tone: tone,
    view: AppView.agenda,
  );
  if (container.read(initialTodayProvider) != state.openDay) {
    container.read(openDayProvider.notifier).open(state.openDay);
    await waitForDatabase(tester);
  }
  // Not to the end: a lit fuse blinks without one.
  await tester.pump(const Duration(seconds: 1));
  return state;
}

/// Opens the whole app on today and on [view], with what was saved in [state]:
/// its tasks, its routines and the size of its agenda. A [pixelRatio] keeps the
/// logical size of its window. Gives the providers of the app.
Future<ProviderContainer> pumpAgendaScene(
  WidgetTester tester,
  AgendaState state, {
  required Tone tone,
  required AppView view,
  double pixelRatio = 1,
}) {
  final scene = state.scene;
  return pumpDay(
    tester,
    tasks: scene.tasks,
    parts: scene.parts,
    removed: scene.removed,
    categories: scene.categories,
    tone: tone,
    physicalSize: state.look.window * pixelRatio,
    pixelRatio: pixelRatio,
    readNow: () => scene.now,
    overrides: [
      initialViewProvider.overrideWithValue(view),
      initialAgendaSizeProvider.overrideWithValue(state.size),
    ],
  );
}
