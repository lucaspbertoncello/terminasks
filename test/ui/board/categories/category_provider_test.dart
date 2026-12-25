import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/categories/category_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/look/today_scene.dart';

void main() {
  test('finds a category by its id, and none without one', () async {
    final categories = todayScene().categories;
    final container = await boardContainer(categories: categories);
    final last = container.listen(
      categoryProvider(categories.last.id),
      (_, _) {},
    );
    expect(last.read(), isNull, reason: 'they did not come yet');

    await boardLoaded(container);

    expect(last.read(), categories.last);
    expect(container.read(categoryProvider('gone')), isNull);
    expect(container.read(categoryProvider(null)), isNull);
  });
}
