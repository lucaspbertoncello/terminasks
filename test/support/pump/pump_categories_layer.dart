import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../look/command_scene.dart';
import '../sound/play_nothing.dart';
import 'pump_day.dart';
import 'pump_layers.dart';
import 'pump_until_done.dart';

/// Shows the whole app over the scene of `command_look.json`, with the panel of
/// the categories open and still. They are [categories], or the ones of the
/// scene, and only the tasks of the ones that are there show. The sounds go to
/// [playSound], also the one of the panel that opens.
///
/// Gives the providers of the app.
Future<ProviderContainer> pumpCategoriesLayer(
  WidgetTester tester, {
  List<Category>? categories,
  Tone tone = Tone.dark,
  Size physicalSize = const Size(1920, 1080),
  SoundPlayer playSound = playNothing,
}) async {
  final scene = commandScene();
  final shown = categories ?? scene.categories;
  bool isHere(String? id) => id == null || shown.any((one) => one.id == id);
  final container = await pumpDay(
    tester,
    tasks: [
      for (final task in scene.tasks)
        if (isHere(task.categoryId)) task,
    ],
    parts: [
      for (final part in scene.parts)
        if (isHere(part.content.categoryId)) part,
    ],
    categories: shown,
    readNow: () => scene.now,
    tone: tone,
    physicalSize: physicalSize,
    playSound: playSound,
  );
  layersOf(tester).open(const CategoriesLayer());
  await settleLayer(tester);
  return container;
}

/// The categories in the database of the app on the screen.
Future<List<Category>> categoriesInDatabase(WidgetTester tester) {
  final container = tester.container();
  return pumpUntilDone(
    tester,
    () => container.read(categoriesRepositoryProvider).all(),
  );
}
