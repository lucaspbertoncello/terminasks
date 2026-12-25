import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

import '../pump/pump_layers.dart';
import 'notes_list_scene.dart';
import 'notes_places.dart';

/// `renomear` of the folder `casa`.
const NotesPlace renameHouse = (spot: NotesSpot.renameFolder, id: 'house');

/// The field of the name of `casa`.
const NotesPlace fieldOfHouse = (spot: NotesSpot.folderName, id: 'house');

/// The name of the folder `casa`.
const NotesPlace houseRow = (spot: NotesSpot.folder, id: 'house');

/// Opens the name of `casa` with the keyboard and writes [name] over it.
Future<void> writeNameOfHouse(WidgetTester tester, String name) async {
  await tabTo(tester, renameHouse);
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  await writeText(tester, name);
}

/// The name of `casa` that is saved.
Future<Object?> savedNameOfHouse(WidgetTester tester) async {
  final rows = await savedRows(tester, 'note_folders');
  return rows.singleWhere((row) => row['id'] == 'house')['name'];
}
