import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/list/listed_routines.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/routines/list/routine_list_panel.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../input/field_gestures.dart';
import '../look/command_scene.dart';
import '../sound/play_nothing.dart';
import 'pump_command_app.dart';
import 'pump_layers.dart';
import 'pump_panel.dart';

/// The day of `command_look.json`.
final Day listToday = Day(2026, 12, 24);

/// The seven routines of the scene, as the list shows them.
List<ListedRoutine> sceneRoutines() {
  return listedRoutines(commandScene().parts, today: listToday);
}

/// The ones of the scene of these [ids], in the order of the list.
List<ListedRoutine> routinesOf(List<String> ids) {
  return [
    for (final routine in sceneRoutines())
      if (ids.contains(routine.part.routineId)) routine,
  ];
}

/// The panel of [routines], which writes in [log] what it asks for. A routine
/// is stopped when [isAccepted], unless [stop] is there to answer. The tags are
/// of [categories], or of those of the scene.
Widget loggedRoutineList(
  List<ListedRoutine> routines, {
  List<String>? log,
  Future<bool> Function(String id)? stop,
  bool isAccepted = true,
  List<Category>? categories,
}) {
  return RoutineListPanel(
    routines: routines,
    categories: categories ?? commandScene().categories,
    today: listToday,
    onEdit: (id) => log?.add('edit $id'),
    onAsk: () => log?.add('ask'),
    onKeep: () => log?.add('keep'),
    onStop: (id) {
      log?.add('stop $id');
      return stop?.call(id) ?? Future.value(isAccepted);
    },
    onNew: () => log?.add('new'),
  );
}

/// Shows the panel of [routines], or of the seven of the scene, as
/// [loggedRoutineList] makes it. Gives back what it asks for.
Future<List<String>> pumpLoggedList(
  WidgetTester tester, {
  List<ListedRoutine>? routines,
  Future<bool> Function(String id)? stop,
  bool isAccepted = true,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
}) async {
  final log = <String>[];
  await pumpPanel(
    tester,
    loggedRoutineList(
      routines ?? sceneRoutines(),
      log: log,
      stop: stop,
      isAccepted: isAccepted,
    ),
    tone: tone,
    physicalSize: physicalSize,
  );
  await tester.pumpAndSettle();
  return log;
}

/// Shows a panel whose list follows what it stops, as the one of the app does:
/// it starts with [routines], and gives back the list, which the test may
/// change too.
///
/// With [isListLate], the panel hears the answer before the list changes, and
/// otherwise after it.
Future<ValueNotifier<List<ListedRoutine>>> pumpLivingList(
  WidgetTester tester, {
  required List<ListedRoutine> routines,
  bool isListLate = false,
  Size physicalSize = const Size(1920, 1080),
}) async {
  final list = ValueNotifier(routines);
  addTearDown(list.dispose);

  Future<bool> stop(String id) async {
    if (isListLate) {
      Future.delayed(const Duration(milliseconds: 20), () => list.drop(id));
    } else {
      list.drop(id);
      // The screen follows the list before the answer comes.
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    return true;
  }

  await pumpPanel(
    tester,
    ValueListenableBuilder(
      valueListenable: list,
      builder: (_, shown, _) => loggedRoutineList(shown, stop: stop),
    ),
    physicalSize: physicalSize,
  );
  await tester.pumpAndSettle();
  return list;
}

/// Changes the list of a panel from outside of it.
extension ChangeRoutines on ValueNotifier<List<ListedRoutine>> {
  /// Takes the routine [id] out.
  void drop(String id) {
    value = [
      for (final routine in value)
        if (routine.part.routineId != id) routine,
    ];
  }
}

/// The box of the list.
final Finder routineBox = find.byKey(const ValueKey('routines'));

/// The part of the list with the key [name].
Finder listPart(String name) {
  return find.descendant(of: routineBox, matching: find.byKey(ValueKey(name)));
}

/// The part [name] of the line of the routine [id].
Finder routinePart(String id, String name) {
  return find.descendant(of: listPart('routine:$id'), matching: listPart(name));
}

/// Clicks [part] and waits for what it opens or closes over the board.
Future<void> clickAndSettle(WidgetTester tester, Finder part) async {
  await clickPart(tester, part);
  await settleLayer(tester);
}

/// Opens the list of the routines over the app on the screen.
Future<void> openRoutineList(WidgetTester tester) async {
  layersOf(tester).open(const RoutineListLayer());
  await settleLayer(tester);
}

/// Shows the app over the scene of `command_look.json`, with the list of the
/// routines open and still, of [parts] or of those of the scene.
Future<ProviderContainer> pumpRoutineListLayer(
  WidgetTester tester, {
  List<RoutinePart>? parts,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  SoundPlayer playSound = playNothing,
}) async {
  final container = await pumpCommandApp(
    tester,
    parts: parts,
    tone: tone,
    physicalSize: physicalSize,
    playSound: playSound,
  );
  await openRoutineList(tester);
  return container;
}
