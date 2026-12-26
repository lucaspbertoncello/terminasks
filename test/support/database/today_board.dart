import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/domain/board/board_filter.dart';

import '../look/today_scene.dart';
import 'board_container.dart';

/// The providers of a board over a database with the categories, the tasks and
/// the notes of [scene].
Future<ProviderContainer> todayBoard(
  TodayScene scene, {
  BoardFilter filter = BoardFilter.empty,
  List<Override> overrides = const [],
}) {
  return boardContainer(
    categories: scene.categories,
    tasks: scene.tasks,
    book: scene.book,
    filter: filter,
    overrides: overrides,
  );
}
