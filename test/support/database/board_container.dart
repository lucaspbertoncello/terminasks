import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/initial_today_provider.dart';
import 'package:terminasks/ui/board/filters/initial_filter_provider.dart';

import '../oracle/measured_moment.dart';
import 'save_parts.dart';

/// The providers of the board over a database in memory that has [tasks], with
/// the clock stopped at [now], which is [measuredMoment] when it is not given.
///
/// The [categories] take the place of the five that a new database has. The
/// routines are the ones that have [parts], and [removed] are the ids, among
/// [tasks], of the ones that were then deleted from their day.
///
/// The board is watched until the test ends, as the screen does: with nobody
/// watching, Riverpod would hold what the database tells. It is still loading:
/// see [boardLoaded].
Future<ProviderContainer> boardContainer({
  List<Task> tasks = const [],
  List<RoutinePart> parts = const [],
  Set<String> removed = const {},
  List<Category>? categories,
  DateTime? now,
  BoardFilter filter = BoardFilter.empty,
  List<Override> overrides = const [],
}) async {
  final moment = now ?? measuredMoment;
  DateTime readNow() => moment;
  final database = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
    now: readNow,
  );
  addTearDown(database.close);
  if (categories != null) {
    await _replaceCategories(database, categories, now: readNow);
  }
  await saveParts(database, parts, now: readNow);
  final repository = TasksRepository(database, now: readNow);
  for (final task in tasks) {
    await repository.add(task);
  }
  for (final id in removed) {
    await repository.delete(id);
  }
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

Future<void> _replaceCategories(
  AppDatabase database,
  List<Category> categories, {
  required DateTime Function() now,
}) async {
  await database.delete(database.categoriesTable).go();
  final repository = CategoriesRepository(database, now: now);
  for (final category in categories) {
    await repository.add(category);
  }
}
