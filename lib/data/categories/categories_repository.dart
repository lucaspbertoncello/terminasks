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
  Stream<List<Category>> watchAll() => _listed().watch();

  /// Every category, in the order of the list, as it is now.
  ///
  /// Throws a `WriteFailure` when the database refuses it: who asks is about to
  /// write.
  Future<List<Category>> all() => guardWrite(() => _listed().get());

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

  /// Saves the name and the color of [category] over the one with its id, or
  /// nothing when there is none. It keeps its place in the list.
  ///
  /// Throws a `WriteFailure` when the database refuses it, as [add] does.
  Future<void> save(Category category) {
    final query = _database.update(_database.categoriesTable)
      ..where((row) => row.id.equals(category.id));
    return guardWrite(
      () => query.write(changedCategoryRow(category, updatedAt: _now())),
    );
  }

  /// Deletes the category with this [id], when there is one. The database takes
  /// it out of the tasks and of the fixed tasks that had it.
  ///
  /// Throws a `WriteFailure` when the database refuses it.
  Future<void> delete(String id) {
    // A delete of drift's own: it also tells who watches the tasks and parts.
    final query = _database.delete(_database.categoriesTable)
      ..where((row) => row.id.equals(id));
    return guardWrite(query.go);
  }

  /// Whether some task that was not removed from its day, or some part of a
  /// fixed task, has the category with this [id].
  ///
  /// Throws a `WriteFailure` when the database refuses the read.
  Future<bool> isUsed(String id) {
    final tasks = _database.select(_database.tasksTable)
      ..where((row) => row.categoryId.equals(id) & row.removed.not());
    final parts = _database.select(_database.routineVersionsTable)
      ..where((row) => row.categoryId.equals(id));
    final used = existsQuery(tasks) | existsQuery(parts);
    final query = _database.selectExpressions([used]);
    return guardWrite(
      () async => (await query.getSingle()).read(used) ?? false,
    );
  }

  Selectable<Category> _listed() {
    final query = _database.select(_database.categoriesTable)
      ..orderBy([
        (row) => OrderingTerm(expression: row.position),
        (row) => OrderingTerm(expression: row.id),
      ]);
    return query.map(categoryFromRow);
  }

  Future<int> _nextPosition() async {
    final last = _database.categoriesTable.position.max();
    final query = _database.selectOnly(_database.categoriesTable)
      ..addColumns([last]);
    final position = (await query.getSingle()).read(last);
    return position == null ? 0 : position + 1;
  }
}
