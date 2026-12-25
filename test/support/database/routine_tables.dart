import 'package:terminasks/data/database/app_database.dart';

import 'sample_rows.dart';

/// Every row that a change of a routine may touch, by the name of its table.
Future<Map<String, List<SampleRow>>> routineTables(AppDatabase database) async {
  return {
    for (final table in [
      'routines',
      'routine_versions',
      'routine_version_weekdays',
      'tasks',
    ])
      table: await rowsOf(database, table),
  };
}
