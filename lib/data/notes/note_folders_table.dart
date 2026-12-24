import 'package:drift/drift.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';

/// The folders of the book of notes.
@DataClassName('NoteFolderRow')
class NoteFoldersTable extends Table {
  @override
  String get tableName => 'note_folders';

  @override
  bool get isStrict => true;

  /// The UUID of the folder.
  TextColumn get id => text()();

  /// The name of the folder.
  TextColumn get name => text()();

  /// When the folder was created.
  TextColumn get createdAt => text().map(const InstantConverter())();

  /// When the folder was last changed.
  TextColumn get updatedAt => text().map(const InstantConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (created_at GLOB '????-??-??T??:??:??.???Z')",
    "CHECK (updated_at GLOB '????-??-??T??:??:??.???Z')",
    'CHECK (length(name) BETWEEN 1 AND 60)',
  ];
}
