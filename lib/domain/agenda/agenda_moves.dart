import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/board/cursor_move.dart';

typedef _Place = ({int column, int row});

/// The id of the block that [move] goes to from the one of [selected], or null
/// when there is nowhere to go.
///
/// Without a selected block, any move gives the first one of the week.
String? moveInAgenda(AgendaWeek week, String? selected, CursorMove move) {
  final columns = [for (final day in week.days) day.blocks];
  final place = _placeOf(columns, selected);
  if (place == null) {
    final filled = columns.where((blocks) => blocks.isNotEmpty);
    return filled.firstOrNull?.first.task.id;
  }
  final (:column, :row) = place;
  final blocks = columns[column];
  return switch (move) {
    CursorMove.up => _inDay(blocks, from: row, to: row - 1),
    CursorMove.down => _inDay(blocks, from: row, to: row + 1),
    CursorMove.first => _inDay(blocks, from: row, to: 0),
    CursorMove.last => _inDay(blocks, from: row, to: blocks.length - 1),
    CursorMove.left => _beside(columns, place, step: -1),
    CursorMove.right => _beside(columns, place, step: 1),
  };
}

_Place? _placeOf(List<List<AgendaBlock>> columns, String? id) {
  for (final (column, blocks) in columns.indexed) {
    final row = blocks.indexWhere((block) => block.task.id == id);
    if (row >= 0) {
      return (column: column, row: row);
    }
  }
  return null;
}

String? _inDay(List<AgendaBlock> blocks, {required int from, required int to}) {
  final isThere = to != from && to >= 0 && to < blocks.length;
  return isThere ? blocks[to].task.id : null;
}

// The next day that has blocks, at the one that starts the nearest.
String? _beside(
  List<List<AgendaBlock>> columns,
  _Place place, {
  required int step,
}) {
  final start = columns[place.column][place.row].span.start;
  int distance(AgendaBlock block) => (block.span.start - start).abs();
  for (
    var column = place.column + step;
    column >= 0 && column < columns.length;
    column += step
  ) {
    if (columns[column].isNotEmpty) {
      final nearest = columns[column].reduce(
        (best, block) => distance(block) < distance(best) ? block : best,
      );
      return nearest.task.id;
    }
  }
  return null;
}
