import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../look/command_scene.dart';
import '../sound/play_nothing.dart';
import 'pump_day.dart';

/// Shows the whole app over the scene of `command_look.json`, with nothing
/// open. The categories are [categories] and the routines have [parts], or
/// those of the scene; only the tasks and the parts of the categories and of
/// the routines that are there show. The day is the measured one.
///
/// Gives the providers of the app.
Future<ProviderContainer> pumpCommandApp(
  WidgetTester tester, {
  List<Category>? categories,
  List<RoutinePart>? parts,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  SoundPlayer playSound = playNothing,
}) {
  final scene = commandScene();
  final shown = categories ?? scene.categories;
  bool isHere(String? id) => id == null || shown.any((one) => one.id == id);
  final shownParts = [
    for (final part in parts ?? scene.parts)
      if (isHere(part.content.categoryId)) part,
  ];
  final routines = {for (final part in shownParts) part.routineId};
  return pumpDay(
    tester,
    tasks: [
      for (final task in scene.tasks)
        if (isHere(task.categoryId) &&
            (task.routineId == null || routines.contains(task.routineId)))
          task,
    ],
    parts: shownParts,
    categories: shown,
    readNow: () => scene.now,
    tone: tone,
    physicalSize: physicalSize,
    playSound: playSound,
  );
}
