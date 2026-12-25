import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/look/today_scene.dart';

void main() {
  test('follows the categories in the database, in their order', () async {
    final categories = todayScene().categories;
    final container = await boardContainer(categories: categories);
    await boardLoaded(container);
    expect(container.read(categoriesProvider).value, categories);

    final garden = Category(
      id: 'gar',
      name: 'Jardim',
      color: CategoryColor.green,
    );
    await container.read(categoriesRepositoryProvider).add(garden);
    await pumpEventQueue();

    expect(container.read(categoriesProvider).value, [...categories, garden]);
  });
}
