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
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

/// The columns of the open day. They are empty while it loads, and say why when
/// the reading fails.
class BoardColumnsView extends ConsumerWidget {
  /// Creates the columns, which fill their room.
  const BoardColumnsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(boardProvider);
    return BoardColumns(
      columns: switch (board) {
        AsyncData(:final value) => value.columns,
        // Whatever the filter leaves out, the failure has where to be told.
        AsyncError() => _emptyColumns(BoardFilter.empty),
        _ => _emptyColumns(ref.watch(boardFilterProvider)),
      },
      emptyText: (status) => _emptyText(board, status),
      cardBuilder: (task, {required isNarrow}) =>
          TaskCardView(task, isNarrow: isNarrow),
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
