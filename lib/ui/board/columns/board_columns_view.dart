import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/empty_column_text.dart';
import 'package:terminasks/domain/tasks/notice/task_notices.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/board/columns/board_columns.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/cursor/board_cursor.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';

/// The columns of the open day. They are empty while it loads, and say why when
/// the reading fails. The cursor of the keyboard goes over them.
class BoardColumnsView extends ConsumerWidget {
  /// Creates the columns, which fill their room.
  const BoardColumnsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(boardProvider);
    final columns = switch (board) {
      AsyncData(:final value) => value.columns,
      // Whatever the filter leaves out, the failure has where to be told.
      AsyncError() => _emptyColumns(BoardFilter.empty),
      _ => _emptyColumns(ref.watch(boardFilterProvider)),
    };
    // The cursor hears from it that a column or the board scrolled.
    return ScrollNotificationObserver(
      child: BoardColumns(
        columns: columns,
        emptyText: (status) => _emptyText(board, status),
        cardBuilder: (task, {required isNarrow}) => MotionPlace(
          key: ValueKey(task.id),
          name: placeOfCard(task.id),
          child: TaskCardView(task, isNarrow: isNarrow),
        ),
        // Selecting another task draws no card again.
        above: Consumer(
          builder: (_, ref, _) => BoardCursor(
            columns: columns,
            selected: ref.watch(selectedTaskProvider),
          ),
        ),
      ),
    );
  }

  List<BoardColumn> _emptyColumns(BoardFilter filter) {
    return boardColumns(const [], filter, categoryIds: const {});
  }

  String? _emptyText(AsyncValue<BoardView> board, TaskStatus status) {
    return switch (board) {
      AsyncData(:final value) => emptyColumnText(
        status,
        isFiltered: value.isFiltered,
      ),
      AsyncError() => readFailureText,
      _ => null,
    };
  }
}
