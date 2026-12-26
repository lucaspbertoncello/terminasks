import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/shell/app_shell.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../backup/fake_backups.dart';
import '../database/fill_board.dart';
import '../database/screen_connection.dart';
import '../oracle/measured_moment.dart';
import '../sound/play_nothing.dart';
import 'pump_shell.dart';

/// More turns than what the database is asked for at once takes.
const int _manyTurns = 20;

/// Shows the whole app on the day of [readNow], which is [measuredMoment] when
/// it is not given, with [tasks] in the database, some of them [removed] from
/// their day, and the routines that have [parts], and waits for the board.
///
/// The [categories] take the place of the five that a new database has, the
/// notes of [book], with the [bodies] as their texts, are saved before the tasks
/// that point at them, and [fill] puts in it what else there is. The sounds go to
/// [playSound] while the sound is on, as [isSoundOn] says that it starts. The
/// copies of the data are the ones of [backups], by default with none due and no
/// key. A [home] takes the place of the shell. Gives the providers of the app.
Future<ProviderContainer> pumpDay(
  WidgetTester tester, {
  List<Task> tasks = const [],
  List<RoutinePart> parts = const [],
  Set<String> removed = const {},
  List<Category>? categories,
  NoteBook? book,
  Map<String, String> bodies = const {},
  Future<void> Function(AppDatabase database)? fill,
  DateTime Function()? readNow,
  BoardFilter filter = BoardFilter.empty,
  HeatChoice heatChoice = const HeatChoice(),
  Tone tone = Tone.dark,
  AppFont font = AppFont.geist,
  Size physicalSize = const Size(1920, 1080),
  double pixelRatio = 1,
  SoundPlayer playSound = playNothing,
  bool isSoundOn = true,
  FakeBackups? backups,
  Widget home = const AppShell(),
  List<Override> overrides = const [],
}) async {
  final now = readNow ?? () => measuredMoment;
  final database = AppDatabase(screenConnection(), now: now);
  // In real time: many tasks would take as many turns of the false one.
  await tester.runAsync(() async {
    await fillBoard(
      database,
      tasks: tasks,
      parts: parts,
      removed: removed,
      categories: categories,
      book: book,
      bodies: bodies,
      now: now,
    );
    await fill?.call(database);
  });
  await pumpShell(
    tester,
    tone: tone,
    font: font,
    physicalSize: physicalSize,
    pixelRatio: pixelRatio,
    readNow: now,
    database: database,
    filter: filter,
    heatChoice: heatChoice,
    playSound: playSound,
    isSoundOn: isSoundOn,
    backups: backups,
    home: home,
    overrides: overrides,
  );
  await waitForDatabase(tester);
  return tester.container();
}

/// Lets the database answer, and the screen follow it, with the clock of the
/// test standing still.
Future<void> waitForDatabase(WidgetTester tester) async {
  for (var turn = 0; turn < _manyTurns; turn++) {
    await tester.pump(Duration.zero);
  }
}
