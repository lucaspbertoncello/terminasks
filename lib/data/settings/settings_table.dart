import 'package:drift/drift.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';

/// The saved preferences, one row for each key.
@DataClassName('SettingRow')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  @override
  bool get isStrict => true;

  /// Which preference it is: the `code` of a `SettingKey`.
  TextColumn get key => text()();

  /// The chosen value, as text.
  TextColumn get value => text()();

  /// When the value was last saved.
  TextColumn get updatedAt => text().map(const InstantConverter())();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  List<String> get customConstraints => [
    "CHECK (updated_at GLOB '????-??-??T??:??:??.???Z')",
  ];
}
