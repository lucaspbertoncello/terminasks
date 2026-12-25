import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/board/keys/board_key_actions.dart';

/// Who does what the keys ask of the board.
final Provider<BoardKeyActions> boardKeyActionsProvider = Provider(
  BoardKeyActions.new,
);
