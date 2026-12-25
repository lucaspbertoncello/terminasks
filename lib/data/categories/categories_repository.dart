import 'package:drift/drift.dart';
import 'package:terminasks/data/categories/category_rows.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/guard_write.dart';
import 'package:terminasks/domain/categories/category.dart';

/// Reads and saves the categories.
class CategoriesRepository {
  /// Creates the repository over a database, with `now` as its clock.
  const CategoriesRepository(this._database, {required this._now});

  final AppDatabase _database;
  final DateTime Function() _now;

  /// Every category, in the order of the list, now and after each change.
  Stream<List<Category>> watchAll() {
    final query = _database.select(_database.categoriesTable)
      ..orderBy([
        (row) => OrderingTerm(expression: row.position),
        (row) => OrderingTerm(expression: row.id),
      ]);
    return query.map(categoryFromRow).watch();
  }

  /// Saves the new [category] at the end of the list.
  ///
  /// Throws a `WriteFailure` when the database refuses it, as it does with a
  /// name that another one has.
  Future<void> add(Category category) {
    return guardWrite(
      () => _database.transaction(() async {
        final row = newCategoryRow(
          category,
          position: await _nextPosition(),
          createdAt: _now(),
        );
        await _database.into(_database.categoriesTable).insert(row);
      }),
    );
  }

  Future<int> _nextPosition() async {
    final last = _database.categoriesTable.position.max();
    final query = _database.selectOnly(_database.categoriesTable)
      ..addColumns([last]);
    final position = (await query.getSingle()).read(last);
    return position == null ? 0 : position + 1;
  }
}
