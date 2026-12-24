import 'package:drift/drift.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';

/// The routines. Only who they are: what each asks for is in its parts.
@DataClassName('RoutineRow')
class RoutinesTable extends Table {
  @override
  String get tableName => 'routines';

  @override
  bool get isStrict => true;

  /// The UUID of the routine.
  TextColumn get id => text()();

  /// When the routine was created.
  TextColumn get createdAt => text().map(const InstantConverter())();

  /// When the routine was last changed.
  TextColumn get updatedAt => text().map(const InstantConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (created_at GLOB '????-??-??T??:??:??.???Z')",
    "CHECK (updated_at GLOB '????-??-??T??:??:??.???Z')",
  ];
}
