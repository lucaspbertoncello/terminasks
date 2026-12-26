import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';

import '../oracle/measured_moment.dart';
import 'fill_board.dart';
import 'screen_connection.dart';

/// The providers of the board over a database in memory that has [tasks], with
/// the clock stopped at [now], which is [measuredMoment] when it is not given.
///
/// The [categories] take the place of the five that a new database has. The
/// routines are the ones that have [parts], and [removed] are the ids, among
/// [tasks], of the ones that were then deleted from their day. The notes of
/// [book] are saved before the tasks that point at them.
///
/// The board is watched until the test ends, as the screen does: with nobody
/// watching, Riverpod would hold what the database tells. It is still loading:
/// see [boardLoaded].
Future<ProviderContainer> boardContainer({
  List<Task> tasks = const [],
  List<RoutinePart> parts = const [],
  Set<String> removed = const {},
  List<Category>? categories,
  NoteBook? book,
  DateTime? now,
  BoardFilter filter = BoardFilter.empty,
  List<Override> overrides = const [],
}) async {
  final moment = now ?? measuredMoment;
  DateTime readNow() => moment;
  final database = AppDatabase(screenConnection(), now: readNow);
  addTearDown(database.close);
  await fillBoard(
    database,
    tasks: tasks,
    parts: parts,
    removed: removed,
    categories: categories,
    book: book,
    now: readNow,
  );
  final container = ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      readNowProvider.overrideWithValue(readNow),
      initialTodayProvider.overrideWithValue(Day.of(moment)),
      initialFilterProvider.overrideWithValue(filter),
      ...overrides,
    ],
  );
  container.listen(boardProvider, (_, _) {});
  return container;
}

/// Waits until the board of [container] stops loading, with the tasks or with
/// the failure.
Future<void> boardLoaded(ProviderContainer container) async {
  final loaded = Completer<void>();
  final subscription = container.listen(boardProvider, (_, board) {
    if (!board.isLoading && !loaded.isCompleted) {
      loaded.complete();
    }
  }, fireImmediately: true);
  await loaded.future;
  subscription.close();
}
