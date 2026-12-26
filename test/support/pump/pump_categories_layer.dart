import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../sound/play_nothing.dart';
import 'pump_command_app.dart';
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
  final container = await pumpCommandApp(
    tester,
    categories: categories,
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
