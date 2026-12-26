import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:terminasks/data/backup/backup_folder.dart';

import 'data_folder.dart';

/// The folder of the copies, beside a database that does not exist yet, on the
/// disk and of this test alone.
final class CopiesPlace {
  /// Creates the folder of the data. The one of the copies is still missing.
  CopiesPlace() : _data = newDataFolder();

  final Directory _data;

  /// Where the database goes.
  late final File database = File('${_data.path}/terminasks.sqlite');

  /// What is under test.
  late final BackupFolder folder = BackupFolder(database: database);

  /// Where the copies go.
  late final Directory copies = Directory('${_data.path}/copias');

  /// The file called [name] among the copies.
  File file(String name) => File('${copies.path}/$name');

  /// The file with the name of the database and this [ending] after it.
  File beside(String ending) => File('${database.path}$ending');

  /// Leaves a file with each of [names] among the copies.
  void leave(Iterable<String> names) {
    copies.createSync();
    for (final name in names) {
      file(name).writeAsStringSync(name);
    }
  }

  /// The name of everything that is among the copies, in no order.
  List<String> get names => [
    for (final entry in copies.listSync()) p.basename(entry.path),
  ];

  /// The name of everything that is in the folder of the data, in no order.
  List<String> get dataNames => [
    for (final entry in _data.listSync()) p.basename(entry.path),
  ];
}
