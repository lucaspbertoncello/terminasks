import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/board/categories/category_actions.dart';
import 'package:terminasks/ui/board/categories/category_actions_provider.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../sound/play_nothing.dart';
import 'actions_scene.dart';
import 'board_container.dart';

/// The first category of [categoryScene], blue.
final Category house = Category(
  id: 'cas',
  name: 'Casa',
  color: CategoryColor.blue,
);

/// The second one, green.
final Category health = Category(
  id: 'sau',
  name: 'Saúde',
  color: CategoryColor.green,
);

/// A board that has loaded, with [house] and [health] as its categories. The
/// new ones get the ids `new1`, `new2` and so on, and the sounds go to
/// [playSound].
Future<ActionsScene> categoryScene({
  SoundPlayer playSound = playNothing,
}) async {
  var made = 0;
  final scene = await ActionsScene.of(
    [],
    categories: [house, health],
    overrides: [
      newIdProvider.overrideWithValue(() => 'new${++made}'),
      soundPlayerProvider.overrideWithValue(playSound),
    ],
  );
  await boardLoaded(scene.container);
  return scene;
}

/// What the person may do to the categories of [scene].
CategoryActions categoryActions(ActionsScene scene) {
  return scene.container.read(categoryActionsProvider);
}

/// The categories in the database of [scene].
Future<List<Category>> savedCategories(ActionsScene scene) {
  return scene.container.read(categoriesRepositoryProvider).all();
}
