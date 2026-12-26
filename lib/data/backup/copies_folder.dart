import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:terminasks/domain/backup/backup_copy.dart';

const String _folderName = 'copias';

/// Where the copies of [database] are: in a folder beside it.
Directory copiesFolderOf(File database) {
  return Directory(p.join(database.parent.path, _folderName));
}

/// The name of each file in [folder], in no order. Without the folder, none.
Future<List<String>> fileNamesIn(Directory folder) async {
  if (!await folder.exists()) {
    return [];
  }
  return [
    await for (final entry in folder.list())
      if (entry is File) p.basename(entry.path),
  ];
}

/// The copies in [folder], the newest first. Without the folder, none.
Future<List<BackupCopy>> copiesIn(Directory folder) async {
  return [
    for (final name in await fileNamesIn(folder))
      ?BackupCopy.fromFileName(name),
  ]..sort();
}
