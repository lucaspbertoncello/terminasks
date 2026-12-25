import 'package:terminasks/domain/board/board_columns.dart';

/// Where a card is among the ones that come in with the whole board: how many
/// columns come before its own, and how many cards are above it.
typedef BoardPlace = ({int column, int row});

/// The last cards that came to the board, by the ids of their tasks. They may be
/// in their places already.
class CardArrivals {
  /// Creates it with no card. When [isBoardComing], the first cards to be shown
  /// come in with the whole board.
  CardArrivals({required this._isBoardComing});

  bool _isBoardComing;

  // With the place of each one that came with the board, and null for the ones
  // that came alone.
  Map<String, BoardPlace?> _cards = const {};

  /// Whether the card of the task [id] is one of them.
  bool has(String id) => _cards.containsKey(id);

  /// The place of the card of the task [id], if it came with the whole board.
  BoardPlace? placeOf(String id) => _cards[id];

  /// The cards of the tasks [ids] come alone.
  void bring(Set<String> ids) => _cards = {for (final id in ids) id: null};

  /// The cards of [columns] come with the board, if it is still to come. It
  /// waits for them while they are null. Tells whether they come.
  bool bringBoard(List<BoardColumn>? columns) {
    if (!_isBoardComing || columns == null) {
      return false;
    }
    _isBoardComing = false;
    _cards = {
      for (final (:status, :tasks) in columns)
        for (final (row, task) in tasks.indexed)
          // The column of the late ones counts also when it is hidden.
          task.id: (column: status.index, row: row),
    };
    return true;
  }

  /// No card comes anymore, not even with the board: nobody sees it.
  void giveUpBoard() => _isBoardComing = false;

  /// No card is on its way.
  void clear() => _cards = const {};
}
