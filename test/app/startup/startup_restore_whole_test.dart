import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/tasks/sample_task.dart';

const String _name = '2026-12-23-081200.sqlite';
const String _aside = '2026-12-24-143600-antes-de-restaurar.sqlite';
const String _asideOfTheUndo = '2026-12-24-143700-antes-de-restaurar.sqlite';

/// Leaves a task called [title] in [file], with the database that the app
/// opens, which was only just closed.
Future<void> _useApp(File file, String title) async {
  final database = openAppDatabase(file, now: () => measuredMoment);
  await TasksRepository(
    database,
    now: () => measuredMoment,
  ).add(sampleTask().copyWith(title: title));
  await database.close();
}

void main() {
  test('restoring a copy opens with it, and restoring what was put aside '
      'undoes it', () async {
    final place = CopiesPlace();
    await _useApp(place.file(_name), newTitle);
    await _useApp(place.database, oldTitle);

    Future<void> restore(BackupCopy copy, DateTime moment) async {
      await place.folder.prepare(copy);
      await place.folder.swap(moment);
    }

    await restore(copyNamed(_name), measuredMoment);

    expect(await titlesAtStartup(place.database), {newTitle});
    expect(place.names, unorderedEquals([_name, _aside]));
    expect(titlesIn(place.file(_aside)), {oldTitle});

    await restore(
      copyNamed(_aside),
      measuredMoment.add(const Duration(minutes: 1)),
    );

    expect(await titlesAtStartup(place.database), {oldTitle});
    expect(place.names, unorderedEquals([_name, _aside, _asideOfTheUndo]));
    expect(titlesIn(place.file(_asideOfTheUndo)), {newTitle});
  });
}
