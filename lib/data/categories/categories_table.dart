import 'package:drift/drift.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';

/// The categories that tasks and routines are sorted by.
@DataClassName('CategoryRow')
class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  @override
  bool get isStrict => true;

  /// The UUID of the category.
  TextColumn get id => text()();

  /// The name, as it was written.
  TextColumn get name => text()();

  /// The name with no accent and in lower case, which no two categories share.
  TextColumn get nameKey => text().unique()();

  /// The code of one of the eight colors.
  TextColumn get color => text()();

  /// The place of the category in the list.
  IntColumn get position => integer()();

  /// When the category was created.
  TextColumn get createdAt => text().map(const InstantConverter())();

  /// When the category was last changed.
  TextColumn get updatedAt => text().map(const InstantConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (created_at GLOB '????-??-??T??:??:??.???Z')",
    "CHECK (updated_at GLOB '????-??-??T??:??:??.???Z')",
    'CHECK (length(name) BETWEEN 1 AND 24 AND name = trim(name))',
    "CHECK (color IN ('blue', 'cyan', 'green', 'yellow', "
        "'orange', 'red', 'violet', 'pink'))",
  ];
}
