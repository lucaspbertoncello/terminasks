import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/empty_column_text.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

/// What there is to show on the board: the columns of [day] as [filter] leaves
/// them, which are null while they load and when the reading failed.
typedef BoardPicture = ({
  Day day,
  BoardFilter filter,
  List<BoardColumn>? columns,
});

/// The columns to draw for a [picture] that has none. Whatever its filter
/// leaves out, the reading that [hasFailed] has where to be told.
List<BoardColumn> emptyColumns(
  BoardPicture picture, {
  required bool hasFailed,
}) {
  return boardColumns(
    const [],
    hasFailed ? BoardFilter.empty : picture.filter,
    categoryIds: const {},
  );
}

/// What the empty column of [status] says in a [picture]: nothing while it
/// loads, or why there is none when the reading [hasFailed].
String? emptyNote(
  BoardPicture picture,
  TaskStatus status, {
  required bool hasFailed,
}) {
  if (picture.columns == null) {
    return hasFailed ? readFailureText : null;
  }
  return emptyColumnText(status, isFiltered: picture.filter.isActive);
}

/// What there is to show now. Its parts change together: the columns are never
/// of another day or of another filter.
final Provider<BoardPicture> boardPictureProvider = Provider((ref) {
  return (
    day: ref.watch(openDayProvider),
    filter: ref.watch(boardFilterProvider),
    columns: switch (ref.watch(boardProvider)) {
      AsyncData(:final value) => value.columns,
      _ => null,
    },
  );
});
