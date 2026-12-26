import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../database/fill_notes.dart';
import '../look/notes_scene.dart';
import 'pump_day.dart';
import 'pump_layers.dart';

/// The panel of the notes.
final Finder notesPanel = find.byKey(const ValueKey('notes'));

/// The button of the status bar that opens the panel and closes it.
final Finder notesButton = find.byKey(const ValueKey('notesButton'));

/// A place of the panel with nothing on it, below the notes of the scene.
const Offset blankOfPanel = Offset(1700, 1000);

/// Shows the whole app at the moment of [notesScene], with [tasks] and the notes
/// of [book] in the database; without it, with those of the scene. The panel of
/// the notes is open and in its place, unless [isOpen] is false.
///
/// Gives the providers of the app.
Future<ProviderContainer> pumpNotes(
  WidgetTester tester, {
  NoteBook? book,
  List<Task> tasks = const [],
  bool isOpen = true,
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  List<Override> overrides = const [],
}) async {
  final scene = notesScene();
  final container = await pumpDay(
    tester,
    tasks: tasks,
    fill: (database) =>
        fillNotes(database, book ?? scene.book, bodies: scene.bodies),
    readNow: () => scene.now,
    tone: tone,
    font: font,
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
    overrides: overrides,
  );
  if (isOpen) {
    await openNotes(tester);
  }
  return container;
}

/// Opens the panel of the notes, and waits for it.
Future<void> openNotes(WidgetTester tester) async {
  tester.container().read(notesPanelProvider.notifier).open();
  await settleLayer(tester);
}
