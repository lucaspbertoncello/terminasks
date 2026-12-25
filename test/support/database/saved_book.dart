import 'package:terminasks/data/database/app_database.dart';

import 'sample_rows.dart';

/// Every row of the folders and of the notes, to tell whether any changed.
Future<List<List<SampleRow>>> savedBook(AppDatabase database) async {
  return [
    await rowsOf(database, 'note_folders'),
    await rowsOf(database, 'notes'),
  ];
}
