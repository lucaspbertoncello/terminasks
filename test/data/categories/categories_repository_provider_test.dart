import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

import '../../support/database/sample_rows.dart';

void main() {
  test('saves in the database of the app, at the time of the app', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        readNowProvider.overrideWithValue(() => savedMoment),
      ],
    );

    await container
        .read(categoriesRepositoryProvider)
        .add(Category(id: 'c1', name: 'Jardim', color: CategoryColor.green));

    final rows = await rowsOf(database, 'categories');
    final row = rows.singleWhere((row) => row['id'] == 'c1');
    expect(row['updated_at'], savedAt);
  });
}
